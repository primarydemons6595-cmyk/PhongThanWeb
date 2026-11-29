// CDP driver for the PtWeb headless test: opens the page in
// chrome-headless-shell, streams console messages + exceptions live,
// waits, then evaluates verification state in the page (with timeouts
// so a blocked renderer cannot hang the driver forever).
'use strict';
const http = require('http');

const CDP = 'http://127.0.0.1:9222';
const PAGE = process.argv[2] || 'http://127.0.0.1:8931/client.html';
const WAIT_MS = parseInt(process.argv[3] || '60000', 10);

// Hard watchdog: never outlive WAIT + 45s.
setTimeout(() => {
  console.log('=== WATCHDOG: forcing exit ===');
  process.exit(2);
}, WAIT_MS + 45000);

function httpJson(method, url) {
  return new Promise((resolve, reject) => {
    const req = http.request(url, { method }, (res) => {
      let body = '';
      res.on('data', (c) => (body += c));
      res.on('end', () => {
        try { resolve(JSON.parse(body)); } catch (e) { reject(new Error(body)); }
      });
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
  const send = (method, params) =>
    new Promise((resolve) => {
      const mid = ++id;
      pending.set(mid, resolve);
      ws.send(JSON.stringify({ id: mid, method, params: params || {} }));
    });
  let logCount = 0;
  ws.addEventListener('message', (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) {
      pending.get(msg.id)(msg.result);
      pending.delete(msg.id);
      return;
    }
    if (msg.method === 'Runtime.consoleAPICalled') {
      const args = (msg.params.args || [])
        .map((a) => (a.value !== undefined ? String(a.value) : a.description || a.type))
        .join(' ');
      logCount++;
      console.log('[console:' + msg.params.type + '] ' + args.slice(0, 300));
    } else if (msg.method === 'Log.entryAdded') {
      logCount++;
      console.log('[log:' + msg.params.entry.level + '] ' + String(msg.params.entry.text).slice(0, 300));
    } else if (msg.method === 'Runtime.exceptionThrown') {
      const d = msg.params.exceptionDetails;
      logCount++;
      console.log('[EXCEPTION] ' + (d.exception && d.exception.description || d.text));
    }
  });
  await new Promise((r) => ws.addEventListener('open', r, { once: true }));
  await send('Runtime.enable');
  await send('Log.enable');
  await send('Page.enable');
  await send('Page.navigate', { url: PAGE });
  console.log('navigated, waiting ' + WAIT_MS + 'ms of real time...');
  await new Promise((r) => setTimeout(r, WAIT_MS));
  const expr = `JSON.stringify({
    frames: window.__ptwFrames || 0,
    lastPresent: window.__ptwLastPresent || null,
    accessCount: (window.__ptwAccessLog || []).length,
    accessTail: (window.__ptwAccessLog || []).slice(-25),
    logTail: (function(){ var el = document.getElementById('log'); return el ? el.textContent.slice(-1500) : ''; })()
  })`;
  const evalRace = Promise.race([
    send('Runtime.evaluate', { expression: expr, returnByValue: true }),
    new Promise((r) => setTimeout(() => r(null), 20000)),
  ]);
  const res = await evalRace;
  console.log('=== PAGE STATE ===');
  if (!res) {
    console.log('EVALUATE TIMED OUT -- renderer main thread is blocked');
  } else {
    try {
      console.log(JSON.stringify(JSON.parse(res.result.value), null, 1));
    } catch (e) {
      console.log('evaluate failed:', JSON.stringify(res).slice(0, 500));
    }
  }
  console.log('=== console lines seen: ' + logCount + ' ===');
  process.exit(0);
}

main().catch((e) => { console.error('CDP driver failed:', e); process.exit(1); });
