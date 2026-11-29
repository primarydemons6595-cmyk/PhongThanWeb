//---------------------------------------------------------------------------
// PtWebPresent.h -- Web present hook for Represent2 (step 2 of the
// Emscripten/Web port). Only compiled in the __EMSCRIPTEN__ branch; the
// Win32/DirectDraw build never sees this file's declarations in use.
//
// CONTRACT (C++ -> JS), version 1:
//
//   C++ side (this header):
//     void PtWebPresent(const void* buffer, int width, int height,
//                       int pitchBytes, int format565or555);
//   is the single present hook of Represent2. KRepresentShell2::RepresentEnd()
//   calls it once per painted frame, AFTER the game has finished drawing the
//   frame into the canvas and BEFORE the canvas is unlocked. It forwards to
//   the imported JS function:
//
//     extern "C" void ptw_js_present(const void* buffer, int width,
//                                    int height, int pitchBytes, int format);
//
//   JS side (to be written in a later step, NOT in step 2):
//   - Must provide `ptw_js_present` as an Emscripten JS library function
//     (mergeInto(LibraryManager.library, { ptw_js_present: function(...) }))
//     linked with --js-library. In the generated JS it is referenced as
//     `_ptw_js_present`, exactly like the other ptw_js_* imports of the
//     reference build (ptw_js_fetch_file, ptw_js_read_range, ...).
//   - Arguments as received in JS (all plain numbers):
//       buffer     : byte offset of the first canvas pixel inside the wasm
//                    linear heap (Module.HEAPU8.buffer). NOT a JS object.
//       width      : canvas width in pixels (> 0).
//       height     : canvas height in pixels (> 0).
//       pitchBytes : bytes per canvas row in the heap; pitchBytes >=
//                    width * 2 and may include padding. JS must stride by
//                    pitchBytes, never assume pitchBytes == width * 2.
//       format     : 565 or 555. Pixel layout is little-endian WORD per
//                    pixel: 565 = RRRRRGGG GGGBBBBB, 555 = 0RRRRRGG GGGBBBBB.
//   - Ownership / lifetime: the buffer is owned by C++ (the canvas surface
//     backing store). It is only guaranteed valid DURING the call: JS must
//     copy/upload the pixels synchronously inside ptw_js_present (e.g.
//     gl.texImage2D / texSubImage2D from a Uint16Array view over
//     HEAPU8.buffer at [buffer, buffer + pitchBytes*height)) and must not
//     retain the view, because (a) the canvas is unlocked and redrawn right
//     after the call and (b) wasm heap growth detaches the old ArrayBuffer.
//   - Expected JS work per call: (re)create the RGB565 WebGL texture if the
//     size changed, upload with gl.UNSIGNED_SHORT_5_6_5 (565) or
//     gl.UNSIGNED_SHORT_5_5_5_1 (555; low bit is always 0 in the source, so
//     alpha reads as opaque after the 1-bit expansion) and draw one
//     fullscreen quad on the page canvas. No pixel conversion on the CPU.
//   - Cadence: called at the game's own paint cadence (30 fps, or 54 fps
//     when config.ini [Client] FPS=1), driven by KMyApp::GameLoop timing --
//     NOT once per emscripten main-loop tick and NOT at a fixed 18 Hz.
//   - Return value: none. Errors on the JS side (no WebGL, lost context)
//     must not throw back into C++; the game keeps running headless.
//---------------------------------------------------------------------------
#ifndef PtWebPresent_H
#define PtWebPresent_H

#if defined(__EMSCRIPTEN__)

#ifdef __cplusplus
extern "C" {
#endif

// Imported from JS (see contract above). Provided by the web shell through
// an Emscripten --js-library file in a later step; intentionally undefined
// in this step.
void ptw_js_present(const void* buffer, int width, int height,
                    int pitchBytes, int format);

#ifdef __cplusplus
}
#endif

// The one present hook of Represent2 in the web build. Defined in
// KRepresentShell2.cpp (web branch of RepresentEnd). format565or555 is
// 565 when the canvas pixel mask is RGB_565 (0xffff), otherwise 555.
void PtWebPresent(const void* buffer, int width, int height,
                  int pitchBytes, int format565or555);

#endif // defined(__EMSCRIPTEN__)

#endif // PtWebPresent_H
