// Attach to the EXISTING frozen target and probe it.
'use strict';
const http = require('http');
setTimeout(() => { console.log('WATCHDOG exit'); process.exit(2); }, 40000);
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
  const list = await httpJson('GET', 'http://127.0.0.1:9222/json/list');
  const t = list.find((x) => x.url.includes('8931'));
  if (!t) { console.log('no target'); process.exit(1); }
  console.log('attaching to', t.id, 'title=', t.title.slice(0, 80));
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0;
  const pending = new Map();
  const send = (method, params) => new Promise((resolve) => {
    const mid = ++id;
    pending.set(mid, resolve);
    ws.send(JSON.stringify({ id: mid, method, params: params || {} }));
  });
  ws.addEventListener('message', (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); return; }
    if (msg.method === 'Debugger.paused') {
      const frames = msg.params.callFrames || [];
      console.log('=== PAUSED (' + frames.length + ' frames) ===');
      frames.slice(0, 25).forEach((f, i) => {
        console.log(i + ': ' + (f.functionName || '(anon)'));
      });
      process.exit(0);
    }
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  console.log('ws open');
  const ev = await Promise.race([
    send('Runtime.evaluate', { expression: '1+1', returnByValue: true }),
    new Promise((r) => setTimeout(() => r('TIMEOUT'), 8000)),
  ]);
  console.log('evaluate result:', JSON.stringify(ev).slice(0, 200));
  await send('Debugger.enable');
  console.log('sending Debugger.pause...');
  await send('Debugger.pause');
  await new Promise((r) => setTimeout(r, 10000));
  console.log('no pause event in 10s');
  process.exit(1);
}
main().catch((e) => { console.error('probe failed:', e); process.exit(1); });
