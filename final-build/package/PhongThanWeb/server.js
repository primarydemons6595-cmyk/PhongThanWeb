// PtWeb test server: static files for dist/ with HTTP Range (206) support
// plus the WebSocket->TCP relay at /tcp?host=&port= (whitelist identical to
// web-port/step3-relay/proxy/relay-proxy.js: only the known Phong Than
// server, ports 5622/6666). Node stdlib only.
'use strict';
const http = require('http');
const fs = require('fs');
const path = require('path');
const net = require('net');
const crypto = require('crypto');

// Serve dist/ when present (dev layout); the shipped package keeps the
// web files next to server.js, so fall back to __dirname.
const ROOT = require('fs').existsSync(path.resolve(__dirname, 'dist', 'client.html'))
  ? path.resolve(__dirname, 'dist')
  : __dirname;
const PORT = parseInt(process.env.PTW_PORT || '8931', 10);
const RELAY_WHITELIST = { '127.0.0.1': [5622, 6666] }; // 2026-11-29 correction (handover package): 160.30.200.169 + 125.253.114.252 are OTHER people's servers - removed; relay only to the user's local server

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript',
  '.wasm': 'application/wasm',
  '.json': 'application/json',
  '.ini': 'text/plain',
  '.txt': 'text/plain',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.bmp': 'image/bmp',
  '.css': 'text/css'
};

const server = http.createServer((req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  if (req.method === 'POST' && req.url.split('?')[0] === '/__log') {
    let body = '';
    req.on('data', (c) => { body += c; });
    req.on('end', () => {
      try { fs.mkdirSync(__dirname + '/build', { recursive: true }); fs.appendFileSync(__dirname + '/build/page.log', body + '\n'); } catch (e) {}
      res.writeHead(204); res.end();
    });
    return;
  }
  let urlPath;
  try { urlPath = decodeURIComponent(req.url.split('?')[0]); } catch (e) { res.writeHead(400); return res.end(); }
  if (urlPath === '/') urlPath = '/client.html';
  const file = path.normalize(path.join(ROOT, urlPath));
  if (!file.startsWith(ROOT)) { res.writeHead(403); return res.end(); }
  fs.stat(file, (err, st) => {
    if (err || !st.isFile()) { try { fs.mkdirSync(__dirname + '/build', { recursive: true }); fs.appendFileSync(__dirname + '/build/404.log', urlPath + '\n'); } catch (e) {} res.writeHead(404); return res.end('not found'); }
    const type = MIME[path.extname(file).toLowerCase()] || 'application/octet-stream';
    const range = req.headers.range;
    if (range) {
      const m = /^bytes=(\d*)-(\d*)$/.exec(range);
      if (m) {
        let start = m[1] === '' ? 0 : parseInt(m[1], 10);
        let end = m[2] === '' ? st.size - 1 : parseInt(m[2], 10);
        if (m[1] === '') { start = st.size - end; end = st.size - 1; }
        if (start >= st.size || end >= st.size || start > end) {
          res.writeHead(416, { 'Content-Range': 'bytes */' + st.size });
          return res.end();
        }
        res.writeHead(206, {
          'Content-Type': type,
          'Content-Range': 'bytes ' + start + '-' + end + '/' + st.size,
          'Accept-Ranges': 'bytes',
          'Content-Length': end - start + 1
        });
        return fs.createReadStream(file, { start, end }).pipe(res);
      }
    }
    res.writeHead(200, {
      'Content-Type': type,
      'Accept-Ranges': 'bytes',
      'Content-Length': st.size
    });
    fs.createReadStream(file).pipe(res);
  });
});

// --- WebSocket -> TCP relay (RFC6455, server side, stdlib) ---
function wsAccept(key) {
  return crypto.createHash('sha1')
    .update(key + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11')
    .digest('base64');
}

server.on('upgrade', (req, socket, head) => {
  const u = new URL(req.url, 'http://x');
  if (u.pathname !== '/tcp') { socket.destroy(); return; }
  const host = u.searchParams.get('host');
  const port = parseInt(u.searchParams.get('port') || '', 10);
  const allowed = RELAY_WHITELIST[host];
  if (!allowed || allowed.indexOf(port) < 0) {
    console.log('[relay] REJECT', host, port);
    socket.destroy();
    return;
  }
  const key = req.headers['sec-websocket-key'];
  if (!key) { socket.destroy(); return; }
  console.log('[relay] connect', host, port);
  const tcp = net.connect(port, host);
  let wsBuf = Buffer.alloc(0);
  let tcpOpen = false;
  const pending = [];
  tcp.on('connect', () => {
    tcpOpen = true;
    socket.write(
      'HTTP/1.1 101 Switching Protocols\r\n' +
      'Upgrade: websocket\r\nConnection: Upgrade\r\n' +
      'Sec-WebSocket-Accept: ' + wsAccept(key) + '\r\n\r\n');
    for (const frame of pending) sendWsFrame(socket, frame);
    pending.length = 0;
  });
  tcp.on('data', (chunk) => {
    if (tcpOpen) sendWsFrame(socket, chunk);
    else pending.push(chunk);
  });
  tcp.on('close', () => socket.destroy());
  tcp.on('error', (e) => { console.log('[relay] tcp error', e.message); socket.destroy(); });
  socket.on('data', (chunk) => {
    wsBuf = Buffer.concat([wsBuf, chunk]);
    for (;;) {
      const parsed = parseWsFrame(wsBuf);
      if (!parsed) break;
      wsBuf = wsBuf.slice(parsed.consumed);
      if (parsed.opcode === 0x8) { tcp.end(); socket.end(); return; }
      if (parsed.opcode === 0x9) { sendWsPong(socket, parsed.payload); continue; }
      if (parsed.opcode === 0x1 || parsed.opcode === 0x2 || parsed.opcode === 0x0) {
        tcp.write(parsed.payload);
      }
    }
  });
  socket.on('close', () => tcp.destroy());
  socket.on('error', () => tcp.destroy());
  if (head && head.length) socket.emit('data', head);
});

function sendWsFrame(socket, payload) {
  const len = payload.length;
  let header;
  if (len < 126) {
    header = Buffer.from([0x82, len]);
  } else if (len < 65536) {
    header = Buffer.alloc(4);
    header[0] = 0x82; header[1] = 126;
    header.writeUInt16BE(len, 2);
  } else {
    header = Buffer.alloc(10);
    header[0] = 0x82; header[1] = 127;
    header.writeUInt32BE(0, 2);
    header.writeUInt32BE(len, 6);
  }
  socket.write(Buffer.concat([header, payload]));
}
function sendWsPong(socket, payload) {
  const header = Buffer.from([0x8A, payload.length]);
  socket.write(Buffer.concat([header, payload]));
}
function parseWsFrame(buf) {
  if (buf.length < 2) return null;
  const fin = (buf[0] & 0x80) !== 0;
  const opcode = buf[0] & 0x0F;
  const masked = (buf[1] & 0x80) !== 0;
  let len = buf[1] & 0x7F;
  let off = 2;
  if (len === 126) {
    if (buf.length < off + 2) return null;
    len = buf.readUInt16BE(off); off += 2;
  } else if (len === 127) {
    if (buf.length < off + 8) return null;
    len = buf.readUInt32BE(off + 4); off += 8;
  }
  let mask = null;
  if (masked) {
    if (buf.length < off + 4) return null;
    mask = buf.slice(off, off + 4); off += 4;
  }
  if (buf.length < off + len) return null;
  let payload = buf.slice(off, off + len);
  if (mask) {
    payload = Buffer.from(payload);
    for (let i = 0; i < payload.length; i++) payload[i] ^= mask[i & 3];
  }
  if (!fin) { /* fragmented client frames are not expected from the shim */ }
  return { opcode, payload, consumed: off + len };
}

server.listen(PORT, '0.0.0.0', () => {
  console.log('[ptweb] serving ' + ROOT + ' on http://0.0.0.0:' + PORT + '/client.html');
});
