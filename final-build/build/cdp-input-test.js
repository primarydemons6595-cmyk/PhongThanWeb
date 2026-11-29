'use strict';
const http = require('http');
const fs = require('fs');
setTimeout(() => { console.log('WATCHDOG'); process.exit(2); }, 300000);
function httpJson(m, u) { return new Promise((res, rej) => { const r = http.request(u, { method: m }, (x) => { let b = ''; x.on('data', c => b += c); x.on('end', () => { try { res(JSON.parse(b)); } catch (e) { rej(new Error(b)); } }); }); r.on('error', rej); r.end(); }); }
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function main() {
  const list = await httpJson('GET', 'http://127.0.0.1:9222/json/list');
  const t = list.find((x) => x.url.includes('probe=final'));
  const ws = new WebSocket(t.webSocketDebuggerUrl);
  let id = 0; const pending = new Map();
  const send = (method, params) => new Promise((resolve) => { const mid = ++id; pending.set(mid, resolve); ws.send(JSON.stringify({ id: mid, method, params: params || {} })); });
  ws.addEventListener('message', (ev) => { const msg = JSON.parse(ev.data); if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); } });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Page.enable'); await send('Input.enable').catch(() => {});
  // wait for the login screen: poll frames counter
  for (let i = 0; i < 40; i++) {
    const ev = await Promise.race([send('Runtime.evaluate', { expression: 'window.__ptwFrames||0', returnByValue: true }), new Promise((r) => setTimeout(() => r(null), 5000))]);
    const f = ev && ev.result && ev.result.result && ev.result.result.value;
    if (f && f > 2) { console.log('frames flowing:', f); break; }
    if (i === 39) console.log('frames never flowed, trying input anyway');
    await sleep(4000);
  }
  await sleep(3000);
  // click the account field (page coords from the verified screenshot)
  await send('Input.dispatchMouseEvent', { type: 'mousePressed', x: 520, y: 428, button: 'left', clickCount: 1 });
  await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x: 520, y: 428, button: 'left', clickCount: 1 });
  await sleep(600);
  // type the test account text
  for (const ch of 'testweb') {
    await send('Input.dispatchKeyEvent', { type: 'keyDown', key: ch, code: 'Key' + ch.toUpperCase(), text: ch, windowsVirtualKeyCode: ch.toUpperCase().charCodeAt(0) });
    await send('Input.dispatchKeyEvent', { type: 'keyUp', key: ch, code: 'Key' + ch.toUpperCase(), windowsVirtualKeyCode: ch.toUpperCase().charCodeAt(0) });
    await sleep(120);
  }
  await sleep(2500);
  const shot = await Promise.race([send('Page.captureScreenshot', { format: 'png' }), new Promise((r) => setTimeout(() => r(null), 30000))]);
  if (shot && shot.result && shot.result.data) { fs.writeFileSync('/tmp/pt-input.png', Buffer.from(shot.result.data, 'base64')); console.log('input screenshot saved'); }
  else console.log('screenshot timeout');
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
