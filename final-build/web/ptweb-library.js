//-----------------------------------------------------------------------------
// ptweb-library.js -- Phong Than web shell JS library (phase B of the
// Emscripten port). Link with:  emcc ... --js-library ptweb-library.js
//
// Implements the four ptw_js_* imports the C++ side expects:
//
//   void ptw_js_present(const void* buffer, int width, int height,
//                       int pitchBytes, int format)
//       Contract: Sources/Represent/Represent2/PtWebPresent.h (step 2).
//       Synchronous WebGL upload (RGB565 / RGB555 texture) + one fullscreen
//       quad; Canvas2D fallback converts to RGBA. Never throws into wasm.
//
//   int ptw_js_relay_url(const char* host, unsigned short port,
//                        char* outUrl, int outUrlSize)
//       Contract: Sources/MultiServer/Rainbow/PtWebRelayClient.h (step 3).
//       Writes "<ws|wss>://<location.host>/tcp?host=<host>&port=<port>"
//       NUL-terminated into outUrl; returns its byte length excl. NUL,
//       or -1 if it does not fit / on failure.
//
//   int ptw_js_fetch_file(const char* path)
//       NEW signature defined by this shell (no C++ declaration exists yet;
//       phase C/E must adopt exactly this). Synchronously fetches
//       <dataBase><path> (whole loose file), writes it into MEMFS at
//       "/" + path, returns the byte length, or -1 on failure.
//       Synchronous XHR is used so the C++ shim needs no Asyncify; if the
//       final build enables Asyncify this same signature still works.
//       Logs one access-log line:  path
//
//   int ptw_js_read_range(const char* path, unsigned int offset,
//                         void* dst, unsigned int length)
//       Contract: Sources/Engine/Src/PtWebIo.h (phase C) -- NOTE the
//       argument order: dst comes BEFORE length. Synchronous HTTP Range
//       GET bytes=offset-(offset+length-1) on <dataBase><path>, copies the
//       bytes into the wasm heap at dst, returns the number of bytes
//       copied (short only at EOF), or < 0 on failure.
//       Logs one access-log line:  path<TAB>offset<TAB>length
//       (access-log contract: step5-manifest/tools/README.md section 3).
//
//   int ptw_js_file_size(const char* path, unsigned int* pSizeOut)
//       Contract: PtWebIo.h (phase C). Writes the true total size of
//       <dataBase><path> as u32 into wasm memory at pSizeOut
//       (HEAPU32[pSizeOut >> 2]); returns 0 on success, < 0 on error.
//       Logs one access-log line:  path   (bare form = file opened).
//
// Verification hooks (read by automated checks / the shell page):
//   window.__ptwFrames      -- number of ptw_js_present calls
//   window.__ptwLastPresent -- {w, h, format, ts} of the last present
//   window.__ptwAccessLog   -- array of access-log lines (see above)
//   window.__ptwDataBase    -- URL prefix for game data, default 'data/'
//                              (client.html may override before wasm starts)
//
// Registration: emsdk 7.0.1 user libraries use addToLibrary(); the classic
// mergeInto(LibraryManager.library, {...}) form is kept as a fallback so
// this file also loads under older toolchains (and under the Node test
// harness in tests/, which stubs both).
//-----------------------------------------------------------------------------


var PtWebLibrary = {
  $PTW: {
    gl: null,            // WebGL context (cached)
    glProg: null,        // shader program
    glTex: null,         // frame texture
    glTexW: 0, glTexH: 0, glTexFmt: 0,
    ctx2d: null,         // Canvas2D fallback context
    imgData: null,       // fallback ImageData (cached per size)
    use2d: false,        // sticky: WebGL unavailable -> Canvas2D
    rangeCache: {},      // "path@offset:length" -> Uint8Array (session cache)
    fileSizes: {},       // path -> total byte size (from ptw_js_file_size)
    manifestMap: null,   // lazily built from window.__ptwManifest
    manifestMapLower: null,

    dataBase: function () {
      try {
        if (typeof window !== 'undefined' && window.__ptwDataBase) {
          return window.__ptwDataBase;
        }
      } catch (e) { /* ignore */ }
      return 'data/';
    },

    logAccess: function (line) {
      try {
        if (typeof window === 'undefined') return;
        if (!window.__ptwAccessLog) window.__ptwAccessLog = [];
        window.__ptwAccessLog.push(line);
      } catch (e) { /* logging must never break the game */ }
    },

    // Size lookup in the manifest the shell already fetched
    // (window.__ptwManifest = [[path, size, version], ...], step 5 format).
    // Exact path first, then case-insensitive. Returns undefined if absent.
    manifestSize: function (path) {
      try {
        if (typeof window === 'undefined' || !window.__ptwManifest) {
          return undefined;
        }
        if (!PTW.manifestMap) {
          PTW.manifestMap = {};
          PTW.manifestMapLower = {};
          var man = window.__ptwManifest;
          for (var i = 0; i < man.length; i++) {
            var e = man[i];
            if (e && e.length >= 2 && typeof e[1] === 'number') {
              PTW.manifestMap[e[0]] = e[1];
              PTW.manifestMapLower[String(e[0]).toLowerCase()] = e[1];
            }
          }
        }
        if (PTW.manifestMap[path] !== undefined) return PTW.manifestMap[path];
        return PTW.manifestMapLower[path.toLowerCase()];
      } catch (e) {
        return undefined;
      }
    },

    normPath: function (p) {
      // MEMFS paths arrive as C strings like "data/maps.pak" or "/data/...";
      // normalise to a manifest-style relative path with forward slashes.
      p = String(p).replace(/\\/g, '/');
      while (p.charAt(0) === '/') p = p.substring(1);
      return p;
    },

    // Synchronous whole/Range fetch. Returns {buf, status, contentRange}
    // or null on transport error.
    syncFetchEx: function (url, rangeHeader) {
      try {
        var xhr = new XMLHttpRequest();
        xhr.open('GET', url, false); // synchronous: the C++ caller cannot await
        xhr.responseType = 'arraybuffer';
        if (rangeHeader) xhr.setRequestHeader('Range', rangeHeader);
        xhr.send(null);
        var cr = null;
        try { cr = xhr.getResponseHeader('Content-Range'); } catch (e) { }
        return { buf: xhr.response, status: xhr.status, contentRange: cr };
      } catch (e) {
        return null;
      }
    },

    // Synchronous whole/Range fetch. Returns ArrayBuffer or null.
    syncFetch: function (url, rangeHeader) {
      var r = PTW.syncFetchEx(url, rangeHeader);
      if (!r) return null;
      return (r.status === 200 || r.status === 206) ? r.buf : null;
    },

    ensureMemfsDir: function (dir) {
      // dir like "/data/sub"; create each level, ignoring EEXIST.
      if (!dir || dir === '/') return;
      var parts = dir.split('/');
      var cur = '';
      for (var i = 0; i < parts.length; i++) {
        if (!parts[i]) continue;
        cur += '/' + parts[i];
        try { FS.mkdir(cur); } catch (e) { /* exists */ }
      }
    },

    findCanvas: function () {
      try {
        if (typeof Module !== 'undefined' && Module.canvas) return Module.canvas;
        if (typeof document === 'undefined') return null;
        return document.getElementById('screen') ||
               document.getElementById('canvas') || null;
      } catch (e) {
        return null;
      }
    },

    initGL: function (canvas) {
      var gl = null;
      try {
        gl = canvas.getContext('webgl', { preserveDrawingBuffer: true,
                                          alpha: false, antialias: false,
                                          depth: false, stencil: false }) ||
             canvas.getContext('experimental-webgl', { alpha: false });
      } catch (e) { gl = null; }
      if (!gl) return null;

      var vs = gl.createShader(gl.VERTEX_SHADER);
      gl.shaderSource(vs,
        'attribute vec2 p; varying vec2 v;' +
        'void main(){ v = vec2(p.x*0.5+0.5, 0.5-p.y*0.5);' +
        ' gl_Position = vec4(p, 0.0, 1.0); }');
      gl.compileShader(vs);
      var fs = gl.createShader(gl.FRAGMENT_SHADER);
      gl.shaderSource(fs,
        'precision mediump float; varying vec2 v;' +
        'uniform sampler2D t;' +
        'void main(){ vec4 c = texture2D(t, v); gl_FragColor = vec4(c.rgb, 1.0); }');
      gl.compileShader(fs);
      var prog = gl.createProgram();
      gl.attachShader(prog, vs);
      gl.attachShader(prog, fs);
      gl.linkProgram(prog);
      if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) return null;
      gl.useProgram(prog);

      var buf = gl.createBuffer();
      gl.bindBuffer(gl.ARRAY_BUFFER, buf);
      gl.bufferData(gl.ARRAY_BUFFER,
        new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW);
      var loc = gl.getAttribLocation(prog, 'p');
      gl.enableVertexAttribArray(loc);
      gl.vertexAttribPointer(loc, 2, gl.FLOAT, false, 0, 0);
      gl.uniform1i(gl.getUniformLocation(prog, 't'), 0);

      PTW.glProg = prog;
      PTW.glTex = gl.createTexture();
      PTW.glTexW = 0; PTW.glTexH = 0; PTW.glTexFmt = 0;
      return gl;
    },

    presentGL: function (canvas, buffer, width, height, pitchBytes, format) {
      if (!PTW.gl) {
        PTW.gl = PTW.initGL(canvas);
        if (!PTW.gl) { PTW.use2d = true; return false; }
      }
      var gl = PTW.gl;
      if (!PTW._diagGL) { PTW._diagGL = 1; try { var _m3 = '[ptw-present] GL path'; console.error(_m3); if (Module.printErr) Module.printErr(_m3); } catch (e) {} }
      try {
        if (canvas.width !== width) canvas.width = width;
        if (canvas.height !== height) canvas.height = height;

        // Fresh view every call: the wasm heap may have grown (detached).
        var rowWords = pitchBytes >> 1;
        var words = new Uint16Array(HEAPU8.buffer, buffer, rowWords * height);
        var packed = words;
        if (format !== 565 || pitchBytes !== width * 2) {
          // Repack tightly (WebGL has no row-stride for these packed
          // types). For 555 there is a second, subtler job: the game's
          // 555 layout keeps R in bits 14..10, G in 9..5, B in 4..0,
          // but WebGL UNSIGNED_SHORT_5_5_5_1 expects R in bits 15..11,
          // G in 10..6, B in 5..1 and alpha in bit 0. Uploading the raw
          // words shifts every channel by one bit and solarises the
          // picture (the Android Chrome bug: desktop checks used the
          // Canvas2D path, phones take this GL path). Shift each word
          // left by 1 and force the alpha bit opaque. 565 data matches
          // UNSIGNED_SHORT_5_6_5 natively, so it is copied verbatim.
          packed = new Uint16Array(width * height);
          for (var y = 0; y < height; y++) {
            var srcRow = y * rowWords, dstRow = y * width;
            if (format === 565) {
              packed.set(words.subarray(srcRow, srcRow + width), dstRow);
            } else {
              for (var x = 0; x < width; x++) {
                packed[dstRow + x] = (words[srcRow + x] << 1) | 1;
              }
            }
          }
        }

        gl.viewport(0, 0, width, height);
        gl.activeTexture(gl.TEXTURE0);
        gl.bindTexture(gl.TEXTURE_2D, PTW.glTex);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
        var internal = (format === 565) ? gl.RGB : gl.RGBA;
        var type = (format === 565) ? gl.UNSIGNED_SHORT_5_6_5
                                    : gl.UNSIGNED_SHORT_5_5_5_1;
        if (PTW.glTexW !== width || PTW.glTexH !== height ||
            PTW.glTexFmt !== format) {
          gl.texImage2D(gl.TEXTURE_2D, 0, internal, width, height, 0,
                        internal, type, packed);
          PTW.glTexW = width; PTW.glTexH = height; PTW.glTexFmt = format;
        } else {
          gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, width, height,
                           internal, type, packed);
        }
        gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4);
        return true;
      } catch (e) {
        return false;
      }
    },

    present2D: function (canvas, buffer, width, height, pitchBytes, format) {
      try {
        if (!PTW.ctx2d) PTW.ctx2d = canvas.getContext('2d');
        if (!PTW.ctx2d) {
          if (!PTW._diag2d) { PTW._diag2d = 1; try { var _m4 = '[ptw-present] no 2d context'; console.error(_m4); if (Module.printErr) Module.printErr(_m4); } catch (e) {} }
          return;
        }
        if (!PTW._diag2dOk) { PTW._diag2dOk = 1; try { var _m5 = '[ptw-present] 2D path'; console.error(_m5); if (Module.printErr) Module.printErr(_m5); } catch (e) {} }
        if (canvas.width !== width) canvas.width = width;
        if (canvas.height !== height) canvas.height = height;
        if (!PTW.imgData || PTW.imgData.width !== width ||
            PTW.imgData.height !== height) {
          PTW.imgData = PTW.ctx2d.createImageData(width, height);
        }
        var rowWords = pitchBytes >> 1;
        var words = new Uint16Array(HEAPU8.buffer, buffer, rowWords * height);
        var out = PTW.imgData.data;
        var is565 = (format === 565);
        var o = 0;
        for (var y = 0; y < height; y++) {
          var row = y * rowWords;
          for (var x = 0; x < width; x++) {
            var v = words[row + x];
            if (is565) {
              var r5 = (v >> 11) & 31, g6 = (v >> 5) & 63, b5 = v & 31;
              out[o++] = (r5 << 3) | (r5 >> 2);
              out[o++] = (g6 << 2) | (g6 >> 4);
              out[o++] = (b5 << 3) | (b5 >> 2);
            } else {
              var r = (v >> 10) & 31, g = (v >> 5) & 31, b = v & 31;
              out[o++] = (r << 3) | (r >> 2);
              out[o++] = (g << 3) | (g >> 2);
              out[o++] = (b << 3) | (b >> 2);
            }
            out[o++] = 255; // 555 low bit is always 0 in the source -> opaque
          }
        }
        PTW.ctx2d.putImageData(PTW.imgData, 0, 0);
      } catch (e) { /* swallow: never throw into wasm */ }
    }
  },
  //--- step 2 contract: PtWebPresent.h -------------------------------------
  //--- input shim: drain the shell's window.__ptwInputQueue ---------------
  // int ptw_js_poll_input(int32* ev): ev layout (8 x int32 + 64 bytes):
  //   ev[0]=type 1=mousedown 2=mouseup 3=mousemove 4=keydown 5=keyup 6=text
  //   ev[1]=x ev[2]=y (canvas pixels)  ev[3]=button  ev[4]=vk  ev[5]=ch
  //   ev[6]=text byte length, text UTF-8 bytes at (ev+8) as char*
  // Returns 1 when an event was written, 0 when the queue is empty.
  ptw_js_poll_input: function (evPtr) {
    try {
      var q = (typeof window !== 'undefined') && window.__ptwInputQueue;
      if (!q || !q.length) return 0;
      var ev = q.shift();
      var H32 = HEAP32, base = evPtr >> 2;
      for (var i = 0; i < 8; i++) H32[base + i] = 0;
      var type = 0, vk = 0, ch = 0;
      if (ev.type === 'mousedown') type = 1;
      else if (ev.type === 'mouseup') type = 2;
      else if (ev.type === 'mousemove') type = 3;
      else if (ev.type === 'keydown' || ev.type === 'keyup') {
        type = (ev.type === 'keydown') ? 4 : 5;
        var code = ev.code || '', key = ev.key || '';
        if (code.indexOf('Key') === 0 && code.length === 4) vk = code.charCodeAt(3);
        else if (code.indexOf('Digit') === 0 && code.length === 6) vk = code.charCodeAt(5);
        else switch (code) {
          case 'Enter': vk = 13; break;
          case 'Backspace': vk = 8; break;
          case 'Tab': vk = 9; break;
          case 'Escape': vk = 27; break;
          case 'Space': vk = 32; break;
          case 'ShiftLeft': case 'ShiftRight': vk = 16; break;
          case 'ControlLeft': case 'ControlRight': vk = 17; break;
          case 'AltLeft': case 'AltRight': vk = 18; break;
          case 'ArrowLeft': vk = 37; break;
          case 'ArrowUp': vk = 38; break;
          case 'ArrowRight': vk = 39; break;
          case 'ArrowDown': vk = 40; break;
          case 'Delete': vk = 46; break;
          default: if (key.length === 1) vk = key.toUpperCase().charCodeAt(0);
        }
        if (ev.type === 'keydown') {
          if (key.length === 1) ch = key.charCodeAt(0);
          else if (vk === 13) ch = 13;
          else if (vk === 8) ch = 8;
          else if (vk === 9) ch = 9;
          else if (vk === 27) ch = 27;
        }
      } else if (ev.type === 'text') {
        type = 6;
        var bytes = unescape(encodeURIComponent(ev.text || ''));
        var n = Math.min(bytes.length, 63);
        H32[base + 6] = n;
        for (var j = 0; j < n; j++) HEAPU8[evPtr + 32 + j] = bytes.charCodeAt(j) & 0xff;
        HEAPU8[evPtr + 32 + n] = 0;
      }
      H32[base + 0] = type;
      H32[base + 1] = ev.x | 0;
      H32[base + 2] = ev.y | 0;
      H32[base + 3] = ev.button | 0;
      H32[base + 4] = vk;
      H32[base + 5] = ch;
      return type ? 1 : 0;
    } catch (e) {
      return 0;
    }
  },

  ptw_js_present__deps: ['$PTW'],
  ptw_js_present: function (buffer, width, height, pitchBytes, format) {
    if (typeof window !== 'undefined' && !window.__ptwPTW) window.__ptwPTW = PTW;
    try {
      if (typeof window !== 'undefined') {
        window.__ptwFrames = (window.__ptwFrames || 0) + 1;
        window.__ptwLastPresent = { w: width, h: height, format: format,
                                    ts: Date.now() };
      }
    } catch (e) { /* ignore */ }
    try {
      if (!buffer || width <= 0 || height <= 0 || pitchBytes < width * 2) {
        return;
      }
      var canvas = PTW.findCanvas();
      if (!canvas) {
        if (!PTW._diagCanvas) { PTW._diagCanvas = 1; try { console.error('[ptw-present] no canvas'); if (Module.printErr) Module.printErr('[ptw-present] no canvas'); } catch (e) {} }
        return;
      }
      if (!PTW._diagFirst) {
        PTW._diagFirst = 1;
        try { var _nz = 0; try { var _w = new Uint16Array(HEAPU8.buffer, buffer, Math.min((pitchBytes >> 1) * height, 1024 * 400)); for (var _i = 0; _i < _w.length; _i += 7) { if (_w[_i]) _nz++; } } catch (e3) { _nz = 'ERR:' + e3.message; } var _m = '[ptw-present] first frame ' + width + 'x' + height + ' pitch=' + pitchBytes + ' fmt=' + format + ' buf=' + buffer + ' nonzeroSamples=' + _nz; console.error(_m); if (Module.printErr) Module.printErr(_m); } catch (e) {}
      }
      if (!PTW.use2d &&
          PTW.presentGL(canvas, buffer, width, height, pitchBytes, format)) {
        return;
      }
      PTW.present2D(canvas, buffer, width, height, pitchBytes, format);
    } catch (e) {
      if (!PTW._diagErr) { PTW._diagErr = 1; try { var _m2 = '[ptw-present] EXC ' + (e && e.message || e); console.error(_m2); if (Module.printErr) Module.printErr(_m2); } catch (e2) {} }
    }
  },

  //--- step 3 contract: PtWebRelayClient.h ---------------------------------
  ptw_js_relay_url__deps: ['$UTF8ToString', '$stringToUTF8',
                           '$lengthBytesUTF8'],
  ptw_js_relay_url: function (hostPtr, port, outPtr, outSize) {
    try {
      var host = UTF8ToString(hostPtr);
      var proto = 'ws://';
      var pageHost = '';
      try {
        proto = (location.protocol === 'https:') ? 'wss://' : 'ws://';
        pageHost = location.host;
      } catch (e) { /* non-browser harness: keep ws:// and empty host */ }
      var url = proto + pageHost + '/tcp?host=' +
                encodeURIComponent(host) + '&port=' + (port & 0xffff);
      var need = lengthBytesUTF8(url) + 1; // + NUL
      if (!outPtr || outSize < need) return -1;
      stringToUTF8(url, outPtr, outSize);
      return need - 1;
    } catch (e) {
      return -1;
    }
  },

  //--- step 5/6 contract (signature defined by this shell, see header) -----
  ptw_js_fetch_file__deps: ['$UTF8ToString', '$FS'],
  ptw_js_fetch_file: function (pathPtr) {
    try {
      var path = PTW.normPath(UTF8ToString(pathPtr));
      if (!path) return -1;
      PTW.logAccess(path);
      var buf = PTW.syncFetch(PTW.dataBase() + path, null);
      if (!buf) return -1;
      var bytes = new Uint8Array(buf);
      try {
        var slash = path.lastIndexOf('/');
        if (slash > 0) PTW.ensureMemfsDir('/' + path.substring(0, slash));
        FS.writeFile('/' + path, bytes);
      } catch (e) {
        return -1;
      }
      return bytes.length;
    } catch (e) {
      return -1;
    }
  },

  //--- phase C contract: PtWebIo.h. NOTE: (path, offset, dst, length). -----
  ptw_js_read_range__deps: ['$UTF8ToString'],
  ptw_js_read_range: function (pathPtr, offset, dstPtr, length) {
    try {
      var path = PTW.normPath(UTF8ToString(pathPtr));
      if (!path || offset < 0 || length <= 0 || !dstPtr) return -1;
      PTW.logAccess(path + '\t' + offset + '\t' + length);
      var key = path + '@' + offset + ':' + length;
      var bytes = PTW.rangeCache[key];
      if (!bytes) {
        var range = 'bytes=' + offset + '-' + (offset + length - 1);
        var buf = PTW.syncFetch(PTW.dataBase() + path, range);
        if (!buf) return -1;
        bytes = new Uint8Array(buf);
        // Bound the session cache (pak pages repeat a lot; 256 entries max).
        var keys = Object.keys(PTW.rangeCache);
        if (keys.length >= 256) PTW.rangeCache = {};
        PTW.rangeCache[key] = bytes;
      }
      var n = Math.min(bytes.length, length);
      HEAPU8.set(bytes.subarray(0, n), dstPtr);
      return n;
    } catch (e) {
      return -1;
    }
  },

  //--- phase C contract: PtWebIo.h ------------------------------------------
  ptw_js_file_size__deps: ['$UTF8ToString'],
  ptw_js_file_size: function (pathPtr, pSizeOutPtr) {
    try {
      var path = PTW.normPath(UTF8ToString(pathPtr));
      if (!path || !pSizeOutPtr) return -1;
      PTW.logAccess(path);
      var size = PTW.fileSizes[path];
      if (size === undefined) {
        size = PTW.manifestSize(path); // step-5 manifest knows every size
      }
      if (size === undefined) {
        // Fallback -- one-byte Range probe: a 206 answer carries the true
        // total in Content-Range ("bytes 0-0/<total>"); a 200 answer means
        // the server ignored Range and sent the whole file (size = length).
        var r = PTW.syncFetchEx(PTW.dataBase() + path, 'bytes=0-0');
        if (!r || (r.status !== 200 && r.status !== 206)) return -1;
        var m = r.contentRange && /\/(\d+)\s*$/.exec(r.contentRange);
        if (m) {
          size = parseInt(m[1], 10);
        } else if (r.buf) {
          size = r.buf.byteLength;
        } else {
          return -1;
        }
        PTW.fileSizes[path] = size;
      }
      HEAPU32[pSizeOutPtr >> 2] = size >>> 0;
      return 0;
    } catch (e) {
      return -1;
    }
  }
};

// Register with Emscripten: addToLibrary() is the emsdk 7.0.1 form;
// mergeInto(LibraryManager.library, ...) is the classic form.
if (typeof addToLibrary === 'function') {
  addToLibrary(PtWebLibrary);
} else {
  mergeInto(LibraryManager.library, PtWebLibrary);
}
