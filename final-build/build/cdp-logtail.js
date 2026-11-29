'use strict';
const http = require('http');
setTimeout(() => { console.log('WATCHDOG'); process.exit(2); }, 45000);
function httpJson(m, u) { return new Promise((res, rej) => { const r = http.request(u, { method: m }, (x) => { let b = ''; x.on('data', c => b += c); x.on('end', () => { try { res(JSON.parse(b)); } catch (e) { rej(new Error(b)); } }); }); r.on('error', rej); r.end(); }); }
async function main() {
  const list = await httpJson('GET', 'http://127.0.0.1:9222/json/list');
  const t = list.find((x) => x.url.includes("probe=final"));
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  const send = (method, params) => new Promise((resolve) => { const mid = ++id; pending.set(mid, resolve); ws.send(JSON.stringify({ id: mid, method, params: params || {} })); });
  ws.addEventListener('message', (ev) => { const msg = JSON.parse(ev.data); if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); } });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  const expr = `(function(){
    var el = document.getElementById('log');
    var P = window.__ptwPTW || {};
    return JSON.stringify({
      frames: window.__ptwFrames || 0,
      use2d: P.use2d, hasGL: !!P.gl, hasCtx2d: !!P.ctx2d,
      diagFirst: !!P._diagFirst, diagErr: !!P._diagErr,
      logTail: el ? el.textContent.slice(-1500) : 'no log el'
    });
  })()`;
  const ev = await Promise.race([send('Runtime.evaluate', { expression: expr, returnByValue: true }), new Promise((r) => setTimeout(() => r(null), 20000))]);
  console.log(ev ? (ev.result && ev.result.result && ev.result.result.value) : 'EVAL TIMEOUT');
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
