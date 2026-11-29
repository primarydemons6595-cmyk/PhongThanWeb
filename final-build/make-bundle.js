// make-bundle.js -- PtWeb preload bundle builder (PRELOAD-FIX, 2026-11-29).
// Replicates the file-selection logic of dist/client.html ptwPreload()
// (boot files + hotlist flag-1 capped, then Ui/**, settings/** txt/ini/lua,
// script/**, spr/** -- manifest order, deduped) and packs the files that
// actually exist on disk into ONE file:
//
//   dist/data/ptw-bundle.bin     'PTWB' + u32le headerLen + header JSON
//                                {v:1, files:[[path, offset, length], ...]}
//                                + concatenated file bytes (offsets are
//                                relative to the start of the data section)
//   dist/data/ptw-bundle.bin.gz  gzip of the .bin (what the shell downloads)
//   dist/data/ptw-bundle.json    meta {id, binSize, gzSize, fileCount,
//                                totalBytes} -- id = sha256 of header JSON,
//                                used by the shell to validate its
//                                IndexedDB-cached copy.
//
// Usage: node make-bundle.js [distDir]
'use strict';
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');
const crypto = require('crypto');

const distDir = process.argv[2] ||
  path.resolve(__dirname, 'dist');
const dataDir = path.join(distDir, 'data');

const manifest = JSON.parse(fs.readFileSync(path.join(dataDir, 'game-manifest.json'), 'utf8'));
const hotlist = JSON.parse(fs.readFileSync(path.join(dataDir, 'game-hotlist.json'), 'utf8'));

// --- selection: mirror of client.html ptwPreload() -------------------------
const inManifest = {};
manifest.forEach((e) => { inManifest[String(e[0]).toLowerCase()] = e[0]; });
const wanted = [];
['config.ini', 'package.ini', 'loose_only.flag', 'loose_index.bin', 'serverlist.ini']
  .forEach((name) => { if (inManifest[name]) wanted.push(inManifest[name]); });

const cap = 5000;
hotlist.forEach((entry) => {
  if (entry[1] === 1 && wanted.length < cap && wanted.indexOf(entry[0]) < 0) {
    wanted.push(entry[0]);
  }
});
manifest.forEach((e) => {
  if (typeof e[1] === 'number' && /^Ui\//i.test(e[0]) && wanted.indexOf(e[0]) < 0) wanted.push(e[0]);
});
manifest.forEach((e) => {
  if (typeof e[1] === 'number' && /^settings\//i.test(e[0]) &&
      /\.(txt|ini|lua)$/i.test(e[0]) && wanted.indexOf(e[0]) < 0) wanted.push(e[0]);
});
manifest.forEach((e) => {
  if (typeof e[1] === 'number' && /^script\//i.test(e[0]) && wanted.indexOf(e[0]) < 0) wanted.push(e[0]);
});
manifest.forEach((e) => {
  if (typeof e[1] === 'number' && /^spr\//i.test(e[0]) && wanted.indexOf(e[0]) < 0) wanted.push(e[0]);
});

// --- keep only files that exist on disk (missing ones 404 in the old flow) -
const files = [];
let skipped = 0;
for (const p of wanted) {
  const full = path.join(dataDir, p);
  if (fs.existsSync(full) && fs.statSync(full).isFile()) files.push(p);
  else skipped++;
}

// --- pack -------------------------------------------------------------------
const chunks = [];
const index = [];
let offset = 0;
for (const p of files) {
  const buf = fs.readFileSync(path.join(dataDir, p));
  index.push([p, offset, buf.length]);
  chunks.push(buf);
  offset += buf.length;
}
const headerJson = JSON.stringify({ v: 1, files: index });
const headerBuf = Buffer.from(headerJson, 'utf8');
const magic = Buffer.from('PTWB', 'ascii');
const lenBuf = Buffer.alloc(4);
lenBuf.writeUInt32LE(headerBuf.length, 0);
const bin = Buffer.concat([magic, lenBuf, headerBuf, ...chunks]);
const id = crypto.createHash('sha256').update(headerBuf).digest('hex');

const binPath = path.join(dataDir, 'ptw-bundle.bin');
fs.writeFileSync(binPath, bin);
const gz = zlib.gzipSync(bin, { level: 6 });
const gzPath = binPath + '.gz';
fs.writeFileSync(gzPath, gz);
const meta = {
  v: 1,
  id,
  binSize: bin.length,
  gzSize: gz.length,
  fileCount: files.length,
  totalBytes: offset,
  builtAt: new Date().toISOString()
};
fs.writeFileSync(path.join(dataDir, 'ptw-bundle.json'), JSON.stringify(meta, null, 1));

console.log('selected=' + wanted.length + ' packed=' + files.length +
  ' skippedMissing=' + skipped);
console.log('bundle bin=' + bin.length + ' bytes, gz=' + gz.length +
  ' bytes (ratio ' + (gz.length / bin.length).toFixed(3) + ')');
console.log('meta id=' + id.slice(0, 16) + '...');
