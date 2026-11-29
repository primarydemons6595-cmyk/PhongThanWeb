'use strict';
const http = require('http');
setTimeout(() => { console.log("WATCHDOG"); process.exit(2); }, 90000);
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
    var c = document.getElementById('screen');
    var out = { w: c.width, h: c.height };
    try {
      var c2 = document.createElement('canvas'); c2.width = c.width; c2.height = c.height;
      var ctx = c2.getContext('2d'); ctx.drawImage(c, 0, 0);
      var d = ctx.getImageData(0, 0, c.width, c.height).data;
      var nz = 0, samples = [];
      for (var i = 0; i < d.length; i += 4013 * 4) { if (d[i] || d[i+1] || d[i+2]) nz++; }
      out.nonBlackSamples = nz;
      out.center = [d[(512*1024+512)*4], d[(512*1024+512)*4+1], d[(512*1024+512)*4+2]];
    } catch (e) { out.err = String(e); }
    out.accessTail = (window.__ptwAccessLog || []).slice(-15);
    out.logTail = (function(){ var el = document.getElementById('log'); return el ? el.textContent.slice(-600) : ''; })();
    return JSON.stringify(out);
  })()`;
  const ev = await Promise.race([send('Runtime.evaluate', { expression: expr, returnByValue: true }), new Promise((r) => setTimeout(() => r(null), 45000))]);
  console.log(ev ? (ev.result && ev.result.result && ev.result.result.value) : 'EVAL TIMEOUT');
  process.exit(0);
}
main().catch((e) => { console.error(e); process.exit(1); });
