//---------------------------------------------------------------------------
// PtWebRepresentFactory.h -- static Represent2 factory for the web build
// (phase A of the Emscripten port).
//
// On Win32 the client loads Represent2.dll with LoadLibrary and resolves
// "CreateRepresentShell" with GetProcAddress (PhongThanClient.cpp,
// InitRepresentShell). A wasm module has no DLLs: Represent2 is linked
// statically into the client, and InitRepresentShell's __EMSCRIPTEN__
// branch calls the function declared here instead. The implementation
// lives in KRepresentShell2.cpp next to CreateRepresentShell() and does
// exactly what that function does: return a new KRepresentShell2 as
// iRepresentShell*.
//
// Phase E (build script) note: no new .cpp is introduced by this header;
// the implementation is inside KRepresentShell2.cpp, which is already a
// Represent2 TU.
//---------------------------------------------------------------------------
#ifndef PtWebRepresentFactory_H
#define PtWebRepresentFactory_H

#if defined(__EMSCRIPTEN__)

struct iRepresentShell;

// Returns a new KRepresentShell2 (ownership passes to the caller, same
// contract as CreateRepresentShell). Never loads any module.
iRepresentShell* PtWeb_CreateRepresentShell();

#endif // defined(__EMSCRIPTEN__)

#endif // PtWebRepresentFactory_H
