'use strict';
const http = require('http');
const CDP = 'http://127.0.0.1:9222';
const PAGE = process.argv[2];
setTimeout(() => { console.log('WATCHDOG'); process.exit(2); }, 60000);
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
  const target = await httpJson('PUT', CDP + '/json/new?' + encodeURIComponent('about:blank'));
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
    if (msg.method === 'Network.loadingFailed') console.log('loadingFailed:', JSON.stringify(msg.params).slice(0, 300));
    if (msg.method === 'Network.responseReceived') console.log('response:', msg.params.response.status, msg.params.response.url.slice(0, 120));
    if (msg.method === 'Page.loadEventFired') console.log('loadEventFired');
    if (msg.method === 'Runtime.consoleAPICalled') console.log('console:', JSON.stringify(msg.params.args.map(a => a.value || a.description || '')).slice(0, 200));
    if (msg.method === 'Runtime.exceptionThrown') console.log('exception:', JSON.stringify(msg.params.exceptionDetails).slice(0, 300));
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Network.enable');
  await send('Page.enable');
  await send('Runtime.enable');
  console.log('navigating to', PAGE);
  const nav = await send('Page.navigate', { url: PAGE });
  console.log('navigate result:', JSON.stringify(nav.result || nav.error || {}).slice(0, 300));
  await new Promise((r) => setTimeout(r, 20000));
  const ev = await send('Runtime.evaluate', { expression: 'JSON.stringify({href: location.href, title: document.title, html: document.documentElement ? document.documentElement.outerHTML.slice(0, 600) : ""})', returnByValue: true });
  console.log('PAGE:', ev.result && ev.result.result ? ev.result.result.value : JSON.stringify(ev).slice(0, 400));
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
