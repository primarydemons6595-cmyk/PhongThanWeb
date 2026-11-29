// Attach to the existing page and dump a MEMFS file via evaluate.
'use strict';
const http = require('http');
setTimeout(() => { console.log('WATCHDOG exit'); process.exit(2); }, 30000);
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
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  const file = process.argv[2] || '/core_init_diag.log';
  const expr = `(function(){ try { var d = Module.FS.readFile('${file}'); return new TextDecoder('utf-8').decode(d); } catch(e) { return 'ERR ' + e; } })()`;
  const res = await send('Runtime.evaluate', { expression: expr, returnByValue: true });
  const v = res.result && res.result.result && res.result.result.value;
  console.log('=== ' + file + ' ===');
  console.log(v !== undefined ? String(v).slice(-4000) : JSON.stringify(res).slice(0, 400));
  process.exit(0);
}
main().catch((e) => { console.error('probe failed:', e); process.exit(1); });
