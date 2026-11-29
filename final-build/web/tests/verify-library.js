// Node verification harness for ptweb-library.js (phase B).
// Stubs the Emscripten library environment (mergeInto/addToLibrary, string
// helpers, HEAPU8, FS, XMLHttpRequest, window/location) and exercises the
// four ptw_js_* functions. Run:  node tests/verify-library.js
'use strict';
const fs = require('fs');
const path = require('path');
const vm = require('vm');

let checks = 0, failed = 0;
function check(cond, name) {
  checks++;
  if (cond) { console.log('PASS ' + name); }
  else { failed++; console.log('FAIL ' + name); }
}

// ---- Fake wasm heap ---------------------------------------------------------
const HEAP_SIZE = 1 << 20;
const heapBuf = new ArrayBuffer(HEAP_SIZE);
global.HEAPU8 = new Uint8Array(heapBuf);
global.HEAPU32 = new Uint32Array(heapBuf);
let heapTop = 1024;
function allocStr(s) {
  const bytes = Buffer.from(s, 'utf8');
  const ptr = heapTop;
  global.HEAPU8.set(bytes, ptr);
  global.HEAPU8[ptr + bytes.length] = 0;
  heapTop += bytes.length + 16;
  return ptr;
}

// ---- Emscripten string helpers (stubs) --------------------------------------
global.UTF8ToString = function (ptr) {
  let end = ptr;
  while (global.HEAPU8[end] !== 0) end++;
  return Buffer.from(global.HEAPU8.subarray(ptr, end)).toString('utf8');
};
global.lengthBytesUTF8 = function (s) { return Buffer.byteLength(s, 'utf8'); };
global.stringToUTF8 = function (s, ptr, max) {
  const bytes = Buffer.from(s, 'utf8');
  const n = Math.min(bytes.length, max - 1);
  global.HEAPU8.set(bytes.subarray(0, n), ptr);
  global.HEAPU8[ptr + n] = 0;
  return n;
};

// ---- Browser-ish globals ------------------------------------------------------
global.window = global;
global.location = { protocol: 'https:', host: 'choi.example.fun' };
global.__ptwDataBase = 'data/';
const memfsFiles = {};
global.FS = {
  mkdir: function (p) { /* pretend ok */ },
  writeFile: function (p, data) { memfsFiles[p] = Buffer.from(data); }
};

// Fake synchronous XHR serving a virtual data/ tree, Range aware.
const serverFiles = {
  'data/config.ini': Buffer.from('[Client]\nFPS=0\n'),
  'data/data/maps.pak': Buffer.alloc(40000, 7)
};
global.XMLHttpRequest = class {
  open(method, url) { this.url = url; }
  setRequestHeader(k, v) { if (k === 'Range') this.range = v; }
  getResponseHeader(k) {
    return (k.toLowerCase() === 'content-range') ? (this.contentRange || null) : null;
  }
  send() {
    const data = serverFiles[this.url];
    if (!data) { this.status = 404; this.response = null; return; }
    if (this.range) {
      const m = /bytes=(\d+)-(\d+)/.exec(this.range);
      const a = parseInt(m[1], 10), b = parseInt(m[2], 10);
      const slice = data.subarray(a, b + 1);
      this.status = 206;
      this.contentRange = 'bytes ' + a + '-' + (a + slice.length - 1) + '/' + data.length;
      this.response = slice.buffer.slice(slice.byteOffset, slice.byteOffset + slice.byteLength);
    } else {
      this.status = 200;
      this.response = data.buffer.slice(data.byteOffset, data.byteOffset + data.byteLength);
    }
  }
};

// ---- Library registration stubs (both forms) ---------------------------------
let registered = null;
global.addToLibrary = function (obj) { registered = obj; };
global.LibraryManager = { library: {} };
global.mergeInto = function (target, obj) { Object.assign(target, obj); registered = obj; };

const libPath = path.join(__dirname, '..', 'ptweb-library.js');
const src = fs.readFileSync(libPath, 'utf8');
vm.runInThisContext(src, { filename: 'ptweb-library.js' });
check(registered !== null, 'library registered via addToLibrary/mergeInto');
const lib = registered;

// ---- ptw_js_relay_url ---------------------------------------------------------
{
  const hostPtr = allocStr('125.253.114.252');
  const outPtr = heapTop; heapTop += 2048;
  const n = lib.ptw_js_relay_url(hostPtr, 5622, outPtr, 1024);
  const url = global.UTF8ToString(outPtr);
  check(url === 'wss://choi.example.fun/tcp?host=125.253.114.252&port=5622',
        'relay_url builds wss URL on https page: ' + url);
  check(n === Buffer.byteLength(url), 'relay_url returns byte length excl NUL');
  const nSmall = lib.ptw_js_relay_url(hostPtr, 6666, outPtr, 8);
  check(nSmall === -1, 'relay_url returns -1 when out buffer too small');
  global.location.protocol = 'http:';
  const n2 = lib.ptw_js_relay_url(hostPtr, 6666, outPtr, 1024);
  check(global.UTF8ToString(outPtr).indexOf('ws://') === 0 && n2 > 0,
        'relay_url uses ws:// on http page');
  global.location.protocol = 'https:';
}

// ---- ptw_js_fetch_file ----------------------------------------------------------
{
  const p = allocStr('config.ini');
  const n = lib.ptw_js_fetch_file(p);
  check(n === serverFiles['data/config.ini'].length, 'fetch_file returns size');
  check(memfsFiles['/config.ini'] &&
        memfsFiles['/config.ini'].equals(serverFiles['data/config.ini']),
        'fetch_file wrote file into MEMFS at /config.ini');
  check(global.__ptwAccessLog.indexOf('config.ini') >= 0,
        'fetch_file logged access line "config.ini"');
  const missing = lib.ptw_js_fetch_file(allocStr('khong-co.ini'));
  check(missing === -1, 'fetch_file returns -1 on 404');
}

// ---- ptw_js_read_range (PtWebIo.h order: path, offset, dst, length) -------------
{
  const p = allocStr('data/maps.pak');
  const dest = heapTop; heapTop += 65536;
  const n = lib.ptw_js_read_range(p, 16384, dest, 16384);
  check(n === 16384, 'read_range returns 16384 bytes for one page');
  check(global.HEAPU8[dest] === 7 && global.HEAPU8[dest + 16383] === 7,
        'read_range copied page bytes into heap at dst');
  check(global.__ptwAccessLog.indexOf('data/maps.pak\t16384\t16384') >= 0,
        'read_range logged "path<TAB>offset<TAB>length"');
  const tail = lib.ptw_js_read_range(p, 39990, dest, 16384);
  check(tail === 10, 'read_range at EOF returns short count (10), got ' + tail);
  const bad = lib.ptw_js_read_range(allocStr('data/nope.pak'), 0, dest, 16);
  check(bad === -1, 'read_range returns -1 on 404');
}

// ---- ptw_js_file_size (PtWebIo.h) ---------------------------------------------------
{
  const p = allocStr('data/maps.pak');
  const outPtr = heapTop; heapTop += 16;
  const rc = lib.ptw_js_file_size(p, outPtr);
  check(rc === 0, 'file_size returns 0 on success (Range/Content-Range fallback)');
  check(global.HEAPU32[outPtr >> 2] === 40000,
        'file_size wrote u32 size 40000 at pSizeOut, got ' +
        global.HEAPU32[outPtr >> 2]);
  const rcBad = lib.ptw_js_file_size(allocStr('data/nope.pak'), outPtr);
  check(rcBad === -1, 'file_size returns -1 on 404');
  // Manifest priority: a path that exists ONLY in the manifest (not on the
  // fake server) must resolve from the manifest without any network fetch.
  global.__ptwManifest = [['data/sound.pak', 777777, 'abc'],
                          ['Ui/Login.ini', 1234, 'def']];
  const rcMan = lib.ptw_js_file_size(allocStr('data/sound.pak'), outPtr);
  check(rcMan === 0 && global.HEAPU32[outPtr >> 2] === 777777,
        'file_size prefers manifest size (777777 for manifest-only file)');
  const rcCase = lib.ptw_js_file_size(allocStr('ui/login.ini'), outPtr);
  check(rcCase === 0 && global.HEAPU32[outPtr >> 2] === 1234,
        'file_size manifest lookup falls back to case-insensitive match');
  delete global.__ptwManifest;
}

// ---- ptw_js_present (headless: no document -> must not throw, must count) --------
{
  const before = global.__ptwFrames || 0;
  let threw = false;
  try {
    lib.ptw_js_present(2048, 4, 2, 8, 565);
  } catch (e) { threw = true; }
  check(!threw, 'present does not throw without DOM');
  check((global.__ptwFrames || 0) === before + 1, 'present increments __ptwFrames');
  check(global.__ptwLastPresent && global.__ptwLastPresent.w === 4 &&
        global.__ptwLastPresent.format === 565,
        'present updates __ptwLastPresent');
}

// ---- client.html inline JS syntax ---------------------------------------------------
{
  const html = fs.readFileSync(path.join(__dirname, '..', 'client.html'), 'utf8');
  const blocks = [];
  const re = /<script>([\s\S]*?)<\/script>/g;
  let m;
  while ((m = re.exec(html)) !== null) blocks.push(m[1]);
  check(blocks.length === 1, 'client.html has exactly 1 inline script block');
  let ok = true;
  try { new vm.Script(blocks[0], { filename: 'client.html.inline.js' }); }
  catch (e) { ok = false; console.log('  inline JS error: ' + e.message); }
  check(ok, 'client.html inline JS parses');
  check(html.indexOf('id="screen"') >= 0, 'client.html canvas id="screen"');
  check(html.indexOf('id="log"') >= 0, 'client.html has <pre id="log"> area');
  check(html.indexOf('game-manifest.json') >= 0 &&
        html.indexOf('game-hotlist.json') >= 0,
        'client.html preloads manifest + hotlist');
  check(html.indexOf('phongthan-web-userdata') >= 0,
        'client.html uses IndexedDB phongthan-web-userdata');
  check(html.indexOf('__ptwInputQueue') >= 0,
        'client.html maintains __ptwInputQueue');
}

console.log('TOTAL ' + (checks - failed) + '/' + checks + ' passed');
process.exit(failed ? 1 : 0);
