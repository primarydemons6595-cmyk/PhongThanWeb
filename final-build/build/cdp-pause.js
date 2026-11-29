// Pause-probe: navigate, wait for boot, then Debugger.pause to capture
// the call stack of a renderer whose main thread never yields.
'use strict';
const http = require('http');
const CDP = 'http://127.0.0.1:9222';
const PAGE = process.argv[2] || 'http://127.0.0.1:8931/client.html';
const WAIT_MS = parseInt(process.argv[3] || '45000', 10);
setTimeout(() => { console.log('WATCHDOG exit'); process.exit(2); }, WAIT_MS + 60000);

function httpJson(method, url) {
  return new Promise((resolve, reject) => {
    const req = http.request(url, { method }, (res) => {
      let body = '';
      res.on('data', (c) => (body += c));
      res.on('end', () => { try { resolve(JSON.parse(body)); } catch (e) { reject(new Error(body)); } });
    });
    req.on('error', reject);
    req.end();
  });
}

async function main() {
  const target = await httpJson('PUT', CDP + '/json/new?' + encodeURIComponent(PAGE));
  const ws = new WebSocket(target.webSocketDebuggerUrl);
  let id = 0;
  const pending = new Map();
  const send = (method, params) => new Promise((resolve) => {
    const mid = ++id;
    pending.set(mid, resolve);
    ws.send(JSON.stringify({ id: mid, method, params: params || {} }));
  });
  ws.addEventListener('message', (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg.result); pending.delete(msg.id); return; }
    if (msg.method === 'Debugger.paused') {
      const frames = msg.params.callFrames || [];
      console.log('=== PAUSED, call stack (' + frames.length + ' frames) ===');
      frames.slice(0, 30).forEach((f, i) => {
        console.log(i + ': ' + (f.functionName || '(anon)') + ' @ ' +
          (f.location ? f.location.scriptId + ':' + f.location.lineNumber + ':' + f.location.columnNumber : '?'));
      });
      send('Debugger.resume').then(() => setTimeout(() => process.exit(0), 500));
    }
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Runtime.enable');
  await send('Debugger.enable');
  await send('Page.enable');
  await send('Page.navigate', { url: PAGE });
  console.log('navigated, waiting ' + WAIT_MS + 'ms then pausing...');
  await new Promise((r) => setTimeout(r, WAIT_MS));
  console.log('sending Debugger.pause');
  await send('Debugger.pause');
  await new Promise((r) => setTimeout(r, 15000));
  console.log('no pause event received');
  process.exit(1);
}
main().catch((e) => { console.error('probe failed:', e); process.exit(1); });
