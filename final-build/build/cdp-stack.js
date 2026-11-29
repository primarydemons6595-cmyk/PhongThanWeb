'use strict';
const http = require('http');
setTimeout(() => { console.log('WATCHDOG'); process.exit(2); }, 30000);
function httpJson(m, u) { return new Promise((res, rej) => { const r = http.request(u, { method: m }, (x) => { let b = ''; x.on('data', c => b += c); x.on('end', () => { try { res(JSON.parse(b)); } catch (e) { rej(new Error(b)); } }); }); r.on('error', rej); r.end(); }); }
async function main() {
  const list = await httpJson('GET', 'http://127.0.0.1:9222/json/list');
  const pages = list.filter((x) => x.url.includes("probe=final"));
  const t = pages.find((x) => x.url.includes("probe=final")) || pages[0];
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  const send = (method, params) => new Promise((resolve) => { const mid = ++id; pending.set(mid, resolve); ws.send(JSON.stringify({ id: mid, method, params: params || {} })); });
  let pausedResolve;
  const pausedP = new Promise((r) => { pausedResolve = r; });
  ws.addEventListener('message', (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); return; }
    if (msg.method === 'Debugger.paused') pausedResolve(msg.params);
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Debugger.enable');
  await send('Debugger.pause');
  const p = await Promise.race([pausedP, new Promise((r) => setTimeout(() => r(null), 12000))]);
  if (!p) { console.log('NO PAUSE (thread busy?)'); process.exit(0); }
  console.log('reason:', p.reason);
  (p.callFrames || []).slice(0, 30).forEach((f, i) => {
    console.log(i, f.functionName || '(anon)', '@', (f.url || '').split('/').pop(), ':', f.location && f.location.lineNumber);
  });
  await send('Debugger.resume');
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
