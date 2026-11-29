'use strict';
const http = require('http'); const fs = require('fs');
const D = process.argv[2];
function httpJson(m, u) { return new Promise((res, rej) => { const r = http.request(u, { method: m }, (x) => { let b = ''; x.on('data', c => b += c); x.on('end', () => { try { res(JSON.parse(b)); } catch (e) { rej(new Error(b)); } }); }); r.on('error', rej); r.end(); }); }
async function main() {
  const t = await httpJson('PUT', 'http://127.0.0.1:9222/json/new?about:blank');
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  const send = (method, params) => new Promise((resolve) => { const mid = ++id; pending.set(mid, resolve); ws.send(JSON.stringify({ id: mid, method, params: params || {} })); });
  ws.addEventListener('message', (ev) => { const msg = JSON.parse(ev.data); if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); } });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Page.enable'); await send('Runtime.enable');
  await send('Emulation.setTouchEmulationEnabled', { enabled: true, maxTouchPoints: 5 });
  const ev = async (expr) => { const r = await send('Runtime.evaluate', { expression: expr, returnByValue: true }); return r.result && r.result.result && r.result.result.value; };
  const shot = async (name) => { const s = await send('Page.captureScreenshot', { format: 'png' }); fs.writeFileSync(name, Buffer.from(s.result.data, 'base64')); console.log('saved', name); };
  const wait = (ms) => new Promise(r => setTimeout(r, ms));
  await send('Page.navigate', { url: 'http://127.0.0.1:8931/client.html?probe=evidence' + Date.now() });
  const t0 = Date.now();
  while (Date.now() - t0 < 120000) { await wait(2500); if ((await ev('window.__ptwFrames||0')) > 5) break; }
  console.log('present log:', await ev('JSON.stringify((window.__ptwLog||[]).filter(function(s){return s.indexOf("ptw-present")>=0||s.indexOf("UiStart")>=0}).slice(0,4))'));
  await shot(D + '/shot-gl-fixed.png');
  const rect = JSON.parse(await ev('(function(){var r=document.getElementById("screen").getBoundingClientRect();return JSON.stringify({l:r.left,t:r.top,w:r.width,h:r.height});})()'));
  const px = rect.l + 520 * rect.w / 1024, py = rect.t + 335 * rect.h / 768;
  await send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: px, y: py, id: 1 }] });
  await send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] });
  await wait(600);
  console.log('activeElement:', await ev('document.activeElement && document.activeElement.id'));
  await send('Input.insertText', { text: 'testweb' });
  await wait(1200);
  await shot(D + '/shot-touch-testweb.png');
  process.exit(0);
}
main().catch(e => { console.error(e); process.exit(1); });
