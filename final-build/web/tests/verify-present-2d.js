'use strict';
// Reuse the harness stubs by loading verify env pieces inline (minimal copy).
const fs=require('fs'), vm=require('vm');
global.window=global;
global.location={protocol:'http:',host:'x'};
global.HEAPU8=new Uint8Array(new ArrayBuffer(1<<20));
global.UTF8ToString=()=>''; global.lengthBytesUTF8=s=>Buffer.byteLength(s);
global.stringToUTF8=()=>0; global.FS={mkdir(){},writeFile(){}};
global.addToLibrary=o=>{global.__lib=o;};
// Fake canvas: webgl -> null, 2d -> recording fake
let putCalls=0, lastImg=null;
const fake2d={ createImageData:(w,h)=>({width:w,height:h,data:new Uint8ClampedArray(w*h*4)}),
  putImageData:(img,x,y)=>{putCalls++; lastImg=img;} };
const fakeCanvas={width:0,height:0,getContext:(t)=> t==='2d'?fake2d:null};
global.Module={canvas:fakeCanvas};
global.document={getElementById:()=>fakeCanvas};
vm.runInThisContext(fs.readFileSync(process.env.HOME+'/workspace/phong-than-offline/web-port/final-build/web/ptweb-library.js','utf8'));
// 2x1 frame, pitch 8 bytes (2 px used + 2 px padding), format 565: red, green
const bufPtr=4096;
const words=new Uint16Array(global.HEAPU8.buffer, bufPtr, 8);
words[0]=0xF800; // red 565
words[1]=0x07E0; // green 565
words[2]=0xDEAD; words[3]=0xBEEF; // padding, must be skipped via pitch
global.__lib.ptw_js_present(bufPtr,2,1,8,565);
console.log('putImageData calls:',putCalls);
console.log('pixel0 RGBA:',Array.from(lastImg.data.subarray(0,4)).join(','));
console.log('pixel1 RGBA:',Array.from(lastImg.data.subarray(4,8)).join(','));
console.log('frames:',global.__ptwFrames,'last:',JSON.stringify(global.__ptwLastPresent));
if(putCalls!==1) process.exit(1);
if(lastImg.data[0]!==255||lastImg.data[1]!==0||lastImg.data[2]!==0||lastImg.data[3]!==255) process.exit(2);
if(lastImg.data[4]!==0||lastImg.data[5]!==255||lastImg.data[6]!==0) process.exit(3);
console.log('PRESENT-2D FALLBACK OK (565->RGBA, pitch stride respected)');
