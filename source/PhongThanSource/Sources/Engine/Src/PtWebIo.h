//---------------------------------------------------------------------------
// PtWebIo.h -- Web IO imports for XPackFile (phase C of the Emscripten/Web
// port). Only compiled in the __EMSCRIPTEN__ branch; the Win32/VC6 build
// never sees this file's contents (the whole body is guarded, exactly like
// PtWebPresent.h / PtWebSound.h).
//
// WHY: on Win32, XPackFile reads .pak archives through a file HANDLE
// (CreateFile / GetFileSize / SetFilePointer / ReadFile / CloseHandle).
// A .pak on the web is a static file served over HTTP and is far too large
// to download whole up front, so the web build replaces those five calls
// with two synchronous JS imports below. XPackFile keeps ONE 16 KB page of
// the pak in a C++-owned cache buffer and serves every read (header, index
// table, element data) out of that page cache, refilling whole pages via
// ptw_js_read_range -- the same 16 KB paging the step-5 manifest/hotlist
// tooling assumes (page p = bytes [p*16384, (p+1)*16384) of the pak).
//
// CONTRACT (C++ -> JS), version 1:
//
//   extern "C" int ptw_js_read_range(const char* path, unsigned int offset,
//                                    void* dst, unsigned int length);
//   extern "C" int ptw_js_file_size(const char* path,
//                                   unsigned int* pSizeOut);
//
// JS side (to be written in a later phase, NOT in phase C):
// - Both functions must be provided as Emscripten JS library functions
//   (mergeInto(LibraryManager.library, { ... })) linked with --js-library.
//   In the generated JS they are referenced as `_ptw_js_read_range` and
//   `_ptw_js_file_size`, like the other ptw_js_* imports of this port
//   (ptw_js_present, ptw_js_fetch_file, ...). Phase E must add them to the
//   link or the wasm link fails with undefined symbols.
// - Both functions are SYNCHRONOUS: when they return, the requested bytes /
//   size must already be final in wasm memory. Returning a promise, or
//   starting an async fetch and returning early, is a contract violation --
//   the C++ caller reads the buffer on the very next instruction. Typical
//   implementations: serve from a page cache the shell has already filled
//   (prefetch per the step-5 hotlist / IndexedDB cache), or a synchronous
//   XMLHttpRequest with a Range header as fallback.
// - ptw_js_read_range arguments (all plain numbers in JS, except path):
//     path   : pointer to a NUL-terminated UTF-8 string in the wasm heap:
//              the pak path EXACTLY as passed to XPackFile::Open (the same
//              string KPakList read from the pak list). JS must read it with
//              UTF8ToString(path) and resolve it against the web data root
//              (the manifest paths of step 5, '/'-separated, case kept).
//              The string is owned by C++; JS must copy it if it wants to
//              keep it beyond the call.
//     offset : byte offset inside the pak file (>= 0). The phase-C C++
//              caller only ever requests page-aligned offsets.
//     dst    : byte offset of the destination inside the wasm linear heap
//              (Module.HEAPU8). NOT a JS object. The buffer is owned by C++
//              (XPackFile's page cache); JS writes into it with
//              HEAPU8.set(bytes, dst) synchronously and must not retain the
//              offset beyond the call (heap growth detaches ArrayBuffers).
//     length : number of bytes requested. The phase-C C++ caller only ever
//              requests exactly PTW_PAK_PAGE_SIZE (16384) bytes, but JS must
//              honour any length correctly.
// - ptw_js_read_range return value:
//     >= 0 : number of bytes actually written to dst. A short count
//            (< length) is allowed ONLY at end-of-file (the last page of
//            the pak). C++ treats a return of 0 or a short page in the
//            middle of a read as failure of the whole read.
//     < 0  : error (file missing, HTTP error, Range not honoured, ...).
//            C++ aborts the current pak operation, mirroring a failed
//            Win32 ReadFile.
// - ptw_js_file_size arguments / return:
//     path     : same rules as above.
//     pSizeOut : pointer (heap byte offset) to an unsigned int in wasm
//                memory, owned by C++; JS writes the total pak size in
//                bytes there (HEAPU32[pSizeOut >> 2] = size) on success.
//     Returns 0 on success, < 0 on error (file missing). This is the web
//     equivalent of Win32 GetFileSize in XPackFile::Open: Open validates
//     the header and every index entry against this size before trusting
//     the pak, so the size must be the true full size, never an estimate.
// - Access logging: every ptw_js_read_range call must append one line
//   "path<TAB>offset<TAB>length" to the shell's access log, in call order
//   (the step-5 hotlist contract); ptw_js_file_size logs the bare "path"
//   form (file opened). Without these lines the hotlist cannot know which
//   pak pages to prefetch.
// - Errors must not throw back into C++; report them through the negative
//   return values above.
//---------------------------------------------------------------------------
#ifndef PtWebIo_H
#define PtWebIo_H

#if defined(__EMSCRIPTEN__)

// Pak page size of the web read path: 16 KB, matching the step-5
// manifest/hotlist paging and the reference web build.
#define PTW_PAK_PAGE_SIZE 16384

// KWin32.h's non-Windows branch does not define INVALID_HANDLE_VALUE, but
// XPackFile's (platform-neutral) constructor/destructor use it as the
// "no file" marker in every build. Provide the Win32 value as a fallback;
// the web branch never passes this marker to any OS call.
#ifndef INVALID_HANDLE_VALUE
#define INVALID_HANDLE_VALUE ((HANDLE)-1)
#endif
#ifndef INVALID_FILE_SIZE
#define INVALID_FILE_SIZE ((DWORD)-1)
#endif

#ifdef __cplusplus
extern "C" {
#endif

// Imported from JS (see contract above). Provided by the web shell through
// an Emscripten --js-library file in a later phase; intentionally undefined
// in this phase.
int ptw_js_read_range(const char* path, unsigned int offset,
                      void* dst, unsigned int length);
int ptw_js_file_size(const char* path, unsigned int* pSizeOut);

#ifdef __cplusplus
}
#endif

#endif // defined(__EMSCRIPTEN__)

#endif // PtWebIo_H
