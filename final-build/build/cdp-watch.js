'use strict';
const http = require('http');
const WAIT = parseInt(process.argv[2] || '150000', 10);
setTimeout(() => { console.log('WATCHDOG'); process.exit(2); }, WAIT + 30000);
function httpJson(m, u) { return new Promise((res, rej) => { const r = http.request(u, { method: m }, (x) => { let b = ''; x.on('data', c => b += c); x.on('end', () => { try { res(JSON.parse(b)); } catch (e) { rej(new Error(b)); } }); }); r.on('error', rej); r.end(); }); }
async function main() {
  const list = await httpJson('GET', 'http://127.0.0.1:9222/json/list');
  const t = list.find((x) => x.url.includes('8931'));
  if (!t) { console.log('no target'); process.exit(1); }
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  const send = (method, params) => new Promise((resolve) => { const mid = ++id; pending.set(mid, resolve); ws.send(JSON.stringify({ id: mid, method, params: params || {} })); });
  ws.addEventListener('message', (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); return; }
    if (msg.method === 'Runtime.consoleAPICalled') {
      const txt = (msg.params.args || []).map((a) => a.value !== undefined ? String(a.value) : (a.description || '')).join(' ');
      if (txt.includes('ptw') || txt.includes('stage')) console.log('[console]', txt.slice(0, 200));
    }
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Runtime.enable');
  const t0 = Date.now();
  const iv = setInterval(async () => {
    const ev = await Promise.race([send('Runtime.evaluate', { expression: 'JSON.stringify({f: window.__ptwFrames||0, ph: window.__ptwPhase||"", cw: (document.getElementById("screen")||{}).width, ch: (document.getElementById("screen")||{}).height})', returnByValue: true }), new Promise((r) => setTimeout(() => r(null), 6000))]);
    const v = ev && ev.result && ev.result.result && ev.result.result.value;
    console.log('[' + ((Date.now() - t0) / 1000).toFixed(0) + 's]', v || 'EVAL TIMEOUT');
  }, 20000);
  setTimeout(() => { clearInterval(iv); process.exit(0); }, WAIT);
}
main().catch((e) => { console.error(e); process.exit(1); });
