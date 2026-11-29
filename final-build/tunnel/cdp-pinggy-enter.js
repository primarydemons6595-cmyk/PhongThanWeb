'use strict';
const http = require('http');
const CDP = 'http://127.0.0.1:9222';
const PAGE = process.argv[2];
setTimeout(() => { console.log('WATCHDOG'); process.exit(2); }, 45000);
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
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Page.enable');
  await new Promise((r) => setTimeout(r, 5000));
  let ev = await send('Runtime.evaluate', { expression: 'document.title', returnByValue: true });
  console.log('title before:', ev.result && ev.result.result ? ev.result.result.value : '?');
  ev = await send('Runtime.evaluate', { expression: 'typeof access === "function" ? (access(), "called") : "no-access-fn"', returnByValue: true });
  console.log('access():', ev.result && ev.result.result ? ev.result.result.value : JSON.stringify(ev).slice(0, 200));
  await new Promise((r) => setTimeout(r, 6000));
  ev = await send('Runtime.evaluate', { expression: 'document.title + " @ " + location.href', returnByValue: true });
  console.log('title after:', ev.result && ev.result.result ? ev.result.result.value : '?');
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
