#!/usr/bin/env node
//---------------------------------------------------------------------------
// relay-proxy.js -- WebSocket -> TCP relay for the Phong Than web port.
//
// Pure Node.js standard library (http / net / crypto). Implements the
// minimum of RFC 6455 needed for binary data frames: handshake, masked
// client frames (incl. fragmentation and 16/64-bit lengths), ping/pong,
// close. The browser client (Emscripten WebSocket API) only ever sends
// unfragmented binary frames, but fragmented frames are reassembled
// correctly anyway.
//
// Route:  GET /tcp?host=<game-server>&port=<5622|6666>  (Upgrade: websocket)
//
// ANTI-OPEN-PROXY RULES (the reason this file exists):
//   - The target HOST is not taken from the request. The request's `host`
//     parameter must equal PT_RELAY_TARGET_HOST exactly, otherwise 403.
//   - The target PORT must be in PT_RELAY_PORTS (default "5622,6666"),
//     otherwise 403. Any other path also gets 404/400.
//   So the proxy can only ever reach the configured game server on the
//   gateway/world ports -- it cannot be used as a general TCP proxy.
//
// Configuration (environment):
//   PT_RELAY_LISTEN_HOST   bind address        (default 127.0.0.1)
//   PT_RELAY_LISTEN_PORT   bind port           (default 8080)
//   PT_RELAY_TARGET_HOST   only allowed target (default 127.0.0.1)
//   PT_RELAY_PORTS         allowed ports, CSV  (default "5622,6666")
//   PT_RELAY_MAX_MESSAGE   max WS message bytes (default 2097152 = 2 MiB)
//   PT_RELAY_MAX_CONN      max simultaneous connections (default 200)
//   PT_RELAY_RATE_BPS      max bytes/sec per connection, both ways
//                          (default 5242880 = 5 MiB/s; 0 disables)
//   PT_RELAY_IDLE_MS       idle timeout ms     (default 120000; 0 disables)
//
// In production this sits behind Caddy (or any reverse proxy) that
// terminates TLS and forwards wss://<domain>/tcp to this process --
// exactly the FS Seaweed layout (Caddy + serve.mjs on the VPS).
//---------------------------------------------------------------------------
'use strict';

const http = require('http');
const net = require('net');
const crypto = require('crypto');

const LISTEN_HOST = process.env.PT_RELAY_LISTEN_HOST || '127.0.0.1';
const LISTEN_PORT = parseInt(process.env.PT_RELAY_LISTEN_PORT || '8080', 10);
const TARGET_HOST = process.env.PT_RELAY_TARGET_HOST || '127.0.0.1';
const ALLOWED_PORTS = new Set(
  (process.env.PT_RELAY_PORTS || '5622,6666')
    .split(',').map((s) => parseInt(s.trim(), 10)).filter((n) => n > 0));
const MAX_MESSAGE = parseInt(process.env.PT_RELAY_MAX_MESSAGE || '2097152', 10);
const MAX_CONN = parseInt(process.env.PT_RELAY_MAX_CONN || '200', 10);
const RATE_BPS = parseInt(process.env.PT_RELAY_RATE_BPS || '5242880', 10);
const IDLE_MS = parseInt(process.env.PT_RELAY_IDLE_MS || '120000', 10);

const WS_GUID = '258EAFA5-E914-47DA-95CA-C5AB0DC85B11';
let activeConnections = 0;

function log(...args) {
  console.log(new Date().toISOString(), ...args);
}

function rejectHttp(res, status, why) {
  res.writeHead(status, { 'Content-Type': 'text/plain' });
  res.end(why);
  log('reject http', status, why);
}

// --- minimal RFC 6455 framing -------------------------------------------

function encodeFrame(opcode, payload) {
  const len = payload.length;
  let header;
  if (len < 126) {
    header = Buffer.alloc(2);
    header[1] = len;
  } else if (len < 65536) {
    header = Buffer.alloc(4);
    header[1] = 126;
    header.writeUInt16BE(len, 2);
  } else {
    header = Buffer.alloc(10);
    header[1] = 127;
    header.writeBigUInt64BE(BigInt(len), 2);
  }
  header[0] = 0x80 | opcode; // FIN + opcode
  return Buffer.concat([header, payload]);
}

// Incremental frame parser. Calls onMessage(opcode, payload) for complete
// (reassembled) data messages, onPing/onClose for control frames.
// Returns false when the stream is protocol-invalid and must be dropped.
class FrameParser {
  constructor(onMessage, onPing, onClose) {
    this.buf = Buffer.alloc(0);
    this.fragOpcode = -1;
    this.fragParts = [];
    this.fragBytes = 0;
    this.onMessage = onMessage;
    this.onPing = onPing;
    this.onClose = onClose;
  }

  push(chunk) {
    this.buf = this.buf.length ? Buffer.concat([this.buf, chunk]) : chunk;
    for (;;) {
      if (this.buf.length < 2) return true;
      const b0 = this.buf[0];
      const b1 = this.buf[1];
      const fin = (b0 & 0x80) !== 0;
      const opcode = b0 & 0x0f;
      const masked = (b1 & 0x80) !== 0;
      let len = b1 & 0x7f;
      let off = 2;
      if (len === 126) {
        if (this.buf.length < off + 2) return true;
        len = this.buf.readUInt16BE(off); off += 2;
      } else if (len === 127) {
        if (this.buf.length < off + 8) return true;
        const big = this.buf.readBigUInt64BE(off); off += 8;
        if (big > BigInt(MAX_MESSAGE)) return false;
        len = Number(big);
      }
      if (!masked) return false; // RFC 6455: client frames MUST be masked
      if (this.buf.length < off + 4) return true;
      const mask = this.buf.slice(off, off + 4); off += 4;
      if (this.buf.length < off + len) return true;
      const payload = Buffer.alloc(len);
      for (let i = 0; i < len; i++) payload[i] = this.buf[off + i] ^ mask[i & 3];
      this.buf = this.buf.slice(off + len);

      if (opcode === 0x8) { this.onClose(); return true; } // clean close; teardown already ran
      if (opcode === 0x9) { this.onPing(payload); continue; }
      if (opcode === 0xA) continue; // pong: ignore
      if (opcode === 0x1 || opcode === 0x2) {
        if (this.fragOpcode !== -1) return false; // new message mid-fragment
        if (fin) {
          if (len > MAX_MESSAGE) return false;
          this.onMessage(opcode, payload);
        } else {
          this.fragOpcode = opcode;
          this.fragParts = [payload];
          this.fragBytes = len;
        }
      } else if (opcode === 0x0) {
        if (this.fragOpcode === -1) return false; // stray continuation
        this.fragParts.push(payload);
        this.fragBytes += len;
        if (this.fragBytes > MAX_MESSAGE) return false;
        if (fin) {
          const full = Buffer.concat(this.fragParts, this.fragBytes);
          const op = this.fragOpcode;
          this.fragOpcode = -1; this.fragParts = []; this.fragBytes = 0;
          this.onMessage(op, full);
        }
      } else {
        return false; // unknown opcode
      }
    }
  }
}

// --- server ---------------------------------------------------------------

const server = http.createServer((req, res) => {
  rejectHttp(res, 404, 'only /tcp websocket upgrades are served');
});

server.on('upgrade', (req, socket, head) => {
  const remote = `${socket.remoteAddress}:${socket.remotePort}`;
  let url;
  try {
    url = new URL(req.url, 'http://relay.invalid');
  } catch {
    socket.destroy();
    return;
  }
  if (url.pathname !== '/tcp') {
    log('reject', remote, 'bad path', url.pathname);
    socket.destroy();
    return;
  }
  // Whitelist: host must be exactly the configured game server, port must
  // be one of the configured game ports. Anything else is refused BEFORE
  // the WebSocket handshake completes (HTTP 403 on the upgrade request).
  const host = url.searchParams.get('host') || '';
  const port = parseInt(url.searchParams.get('port') || '', 10);
  if (host !== TARGET_HOST) {
    log('reject', remote, 'host not whitelisted:', host);
    socket.end('HTTP/1.1 403 Forbidden\r\nContent-Length: 0\r\n\r\n');
    return;
  }
  if (!ALLOWED_PORTS.has(port)) {
    log('reject', remote, 'port not whitelisted:', port);
    socket.end('HTTP/1.1 403 Forbidden\r\nContent-Length: 0\r\n\r\n');
    return;
  }
  if (activeConnections >= MAX_CONN) {
    log('reject', remote, 'too many connections');
    socket.end('HTTP/1.1 503 Service Unavailable\r\nContent-Length: 0\r\n\r\n');
    return;
  }
  const key = req.headers['sec-websocket-key'];
  if (!key || (req.headers.upgrade || '').toLowerCase() !== 'websocket') {
    socket.end('HTTP/1.1 400 Bad Request\r\nContent-Length: 0\r\n\r\n');
    return;
  }

  const accept = crypto.createHash('sha1').update(key + WS_GUID).digest('base64');
  socket.write(
    'HTTP/1.1 101 Switching Protocols\r\n' +
    'Upgrade: websocket\r\n' +
    'Connection: Upgrade\r\n' +
    `Sec-WebSocket-Accept: ${accept}\r\n\r\n`);

  activeConnections++;
  log('connect', remote, '->', `${TARGET_HOST}:${port}`);

  const tcp = net.connect(port, TARGET_HOST);
  tcp.setNoDelay(true);

  let closed = false;
  let lastActivity = Date.now();
  let rateWindowStart = Date.now();
  let rateWindowBytes = 0;

  const idleTimer = IDLE_MS > 0 ? setInterval(() => {
    if (Date.now() - lastActivity > IDLE_MS) {
      log('idle timeout', remote);
      teardown();
    }
  }, Math.min(IDLE_MS, 30000)) : null;

  function rateOk(nbytes) {
    if (RATE_BPS <= 0) return true;
    const now = Date.now();
    if (now - rateWindowStart >= 1000) {
      rateWindowStart = now;
      rateWindowBytes = 0;
    }
    rateWindowBytes += nbytes;
    return rateWindowBytes <= RATE_BPS;
  }

  function teardown() {
    if (closed) return;
    closed = true;
    if (idleTimer) clearInterval(idleTimer);
    activeConnections--;
    try { socket.destroy(); } catch { /* already gone */ }
    try { tcp.destroy(); } catch { /* already gone */ }
    log('close', remote);
  }

  const parser = new FrameParser(
    (opcode, payload) => {
      lastActivity = Date.now();
      if (!rateOk(payload.length)) {
        log('rate limit', remote);
        teardown();
        return;
      }
      // WS is message-based, TCP is a stream: boundaries do not matter,
      // bytes are written in arrival order, untouched.
      tcp.write(payload);
    },
    (payload) => { try { socket.write(encodeFrame(0xA, payload)); } catch { teardown(); } },
    () => {
      try { socket.write(encodeFrame(0x8, Buffer.alloc(0))); } catch { /* ignore */ }
      teardown();
    });

  socket.on('data', (chunk) => {
    let ok = true;
    try { ok = parser.push(chunk); } catch { ok = false; }
    if (!ok) {
      log('protocol error', remote);
      teardown();
    }
  });
  socket.on('error', teardown);
  socket.on('close', teardown);

  tcp.on('data', (chunk) => {
    lastActivity = Date.now();
    if (!rateOk(chunk.length)) {
      log('rate limit', remote);
      teardown();
      return;
    }
    try { socket.write(encodeFrame(0x2, chunk)); } catch { teardown(); }
  });
  tcp.on('error', (err) => {
    log('tcp error', remote, err.message);
    teardown();
  });
  tcp.on('close', teardown);

  if (head && head.length) {
    try { if (!parser.push(head)) teardown(); } catch { teardown(); }
  }
});

server.listen(LISTEN_PORT, LISTEN_HOST, () => {
  log(`relay listening on ${LISTEN_HOST}:${LISTEN_PORT}, ` +
      `target host ${TARGET_HOST}, ports ${[...ALLOWED_PORTS].join(',')}`);
});
