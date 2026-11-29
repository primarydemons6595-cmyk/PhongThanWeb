'use strict';
const http = require('http'); const fs = require('fs');
const URL_PAGE = process.argv[2], WAITMS = parseInt(process.argv[3] || '60000', 10), OUTFILE = process.argv[4] || '';
function httpJson(m, u) { return new Promise((res, rej) => { const r = http.request(u, { method: m }, (x) => { let b = ''; x.on('data', c => b += c); x.on('end', () => { try { res(JSON.parse(b)); } catch (e) { rej(new Error(b)); } }); }); r.on('error', rej); r.end(); }); }
async function main() {
  const t = await httpJson('PUT', 'http://127.0.0.1:9222/json/new?' + encodeURIComponent(URL_PAGE));
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  const send = (method, params) => new Promise((resolve) => { const mid = ++id; pending.set(mid, resolve); ws.send(JSON.stringify({ id: mid, method, params: params || {} })); });
  ws.addEventListener('message', (ev) => { const msg = JSON.parse(ev.data); if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); } });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Page.enable'); await send('Runtime.enable');
  const t0 = Date.now();
  while (Date.now() - t0 < WAITMS) {
    await new Promise(r => setTimeout(r, 3000));
    const ev = await send('Runtime.evaluate', { expression: 'JSON.stringify({frames:window.__ptwFrames||0,phase:window.__ptwPhase||"",pct:window.__ptwPreloadPct||0,ready:(window.__ptwLog||[]).some(function(s){return s.indexOf("UiStart.ready")>=0}),bundle:(window.__ptwLog||[]).filter(function(s){return s.indexOf("bundle")>=0}).slice(-2)})', returnByValue: true });
    const state = ev && ev.result && ev.result.result && ev.result.result.value;
    console.log(((Date.now() - t0) / 1000).toFixed(0) + 's', state);
    try { const s = JSON.parse(state); if (s.frames > 5) break; } catch (e) {}
  }
  if (OUTFILE) {
    const shot = await send('Page.captureScreenshot', { format: 'png' });
    if (shot && shot.result && shot.result.data) { fs.writeFileSync(OUTFILE, Buffer.from(shot.result.data, 'base64')); console.log('shot saved', OUTFILE); }
    else console.log('shot FAILED');
  }
  process.exit(0);
}
main().catch(e => { console.error(e); process.exit(1); });
