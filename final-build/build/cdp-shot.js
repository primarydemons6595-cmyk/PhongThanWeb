'use strict';
const http = require('http');
const fs = require('fs');
setTimeout(() => { console.log('WATCHDOG'); process.exit(2); }, 40000);
function httpJson(m, u) { return new Promise((res, rej) => { const r = http.request(u, { method: m }, (x) => { let b = ''; x.on('data', c => b += c); x.on('end', () => { try { res(JSON.parse(b)); } catch (e) { rej(new Error(b)); } }); }); r.on('error', rej); r.end(); }); }
async function main() {
  const list = await httpJson('GET', 'http://127.0.0.1:9222/json/list');
  const t = list.find((x) => x.url.includes("probe=final"));
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  const send = (method, params) => new Promise((resolve) => { const mid = ++id; pending.set(mid, resolve); ws.send(JSON.stringify({ id: mid, method, params: params || {} })); });
  ws.addEventListener('message', (ev) => { const msg = JSON.parse(ev.data); if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); } });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  const ev = await Promise.race([send('Runtime.evaluate', { expression: 'JSON.stringify({frames: window.__ptwFrames||0, last: window.__ptwLastPresent||null, phase: window.__ptwPhase||""})', returnByValue: true }), new Promise((r) => setTimeout(() => r(null), 5000))]);
  console.log('state:', ev ? (ev.result && ev.result.result && ev.result.result.value) : 'EVAL TIMEOUT');
  const shot = await Promise.race([send('Page.captureScreenshot', { format: 'png' }), new Promise((r) => setTimeout(() => r(null), 40000))]);
  if (shot && shot.result && shot.result.data) { fs.writeFileSync('/home/hatch/workspace/phong-than-offline/web-port/final-build/build/shot1.png', Buffer.from(shot.result.data, 'base64')); console.log('screenshot saved'); }
  else console.log('screenshot failed/timeout');
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
