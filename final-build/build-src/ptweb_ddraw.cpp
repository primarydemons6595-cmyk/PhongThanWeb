/* PtWeb final-build shims:
   1) lua_outerrmsg / lua_outoutmsg normally live in lua.c, which is
      excluded from the web link (it carries the standalone main()).
      Bodies copied verbatim from lua.c.
   2) Out-of-line definitions for the DirectDraw COM shim structs
      declared in KWin32.h (Emscripten section). The web canvas path
      never calls these (KCanvas uses its RAM surface), so they are
      success/no-op stubs; CreateSurface hands back a static dummy
      surface so legacy init code does not deref NULL.
   3) iCoreShell::GetItemColor is the Itanium key function of the
      iCoreShell interface: declared in CoreShell.h, never defined in
      the original source (only the KCoreShell override exists), so no
      TU ever emitted its typeinfo/vtable. Defining it here gives the
      typeinfo a home for the merged single-binary web link. */
#include <stdio.h>
#include "KWin32.h"
#include "CoreShell.h"

int IsBadReadPtr(const void *, unsigned int) { return 0; }

int iCoreShell::GetItemColor(unsigned int) { return 0; }

/* ---- IDirectDraw ---- */
unsigned long IDirectDraw::Release() { return 0; }
HRESULT IDirectDraw::CreateClipper(DWORD, IDirectDrawClipper **pp, void *) {
    static IDirectDrawClipper s_clipper;
    if (pp) *pp = &s_clipper;
    return 0;
}
HRESULT IDirectDraw::CreateSurface(DDSURFACEDESC *, IDirectDrawSurface **pp, void *) {
    static IDirectDrawSurface s_surface;
    if (pp) *pp = &s_surface;
    return 0;
}
HRESULT IDirectDraw::GetDisplayMode(DDSURFACEDESC *) { return 0; }
HRESULT IDirectDraw::RestoreDisplayMode() { return 0; }
HRESULT IDirectDraw::SetCooperativeLevel(HWND, DWORD) { return 0; }
HRESULT IDirectDraw::SetDisplayMode(DWORD, DWORD, DWORD) { return 0; }
HRESULT IDirectDraw::WaitForVerticalBlank(DWORD, HANDLE) { return 0; }
HRESULT IDirectDraw::FlipToGDISurface() { return 0; }
HRESULT IDirectDraw::GetGDISurface(IDirectDrawSurface **pp) {
    static IDirectDrawSurface s_surface;
    if (pp) *pp = &s_surface;
    return 0;
}
HRESULT IDirectDraw::GetCaps(void *, void *) { return 0; }
HRESULT IDirectDraw::GetVerticalBlankStatus(int *b) { if (b) *b = 1; return 0; }
HRESULT IDirectDraw::EnumDisplayModes(DWORD, DDSURFACEDESC *, void *, void *) { return 0; }

/* ---- IDirectDrawSurface ---- */
unsigned long IDirectDrawSurface::AddRef() { return 1; }
unsigned long IDirectDrawSurface::Release() { return 0; }
HRESULT IDirectDrawSurface::AddAttachedSurface(IDirectDrawSurface *) { return 0; }
HRESULT IDirectDrawSurface::Blt(RECT *, IDirectDrawSurface *, RECT *, DWORD, void *) { return 0; }
HRESULT IDirectDrawSurface::BltFast(DWORD, DWORD, IDirectDrawSurface *, RECT *, DWORD) { return 0; }
HRESULT IDirectDrawSurface::Flip(IDirectDrawSurface *, DWORD) { return 0; }
HRESULT IDirectDrawSurface::GetAttachedSurface(DDSCAPS *, IDirectDrawSurface **pp) {
    static IDirectDrawSurface s_surface;
    if (pp) *pp = &s_surface;
    return 0;
}
HRESULT IDirectDrawSurface::GetSurfaceDesc(DDSURFACEDESC *desc) {
    if (desc) {
        desc->dwWidth = 1024;
        desc->dwHeight = 768;
        desc->lPitch = 2048;
    }
    return 0;
}
HRESULT IDirectDrawSurface::IsLost() { return 0; }
HRESULT IDirectDrawSurface::Lock(RECT *, DDSURFACEDESC *desc, DWORD, HANDLE) {
    static unsigned short s_pixels[1024 * 768];
    if (desc) {
        desc->lpSurface = s_pixels;
        desc->lPitch = 2048;
        desc->dwWidth = 1024;
        desc->dwHeight = 768;
    }
    return 0;
}
HRESULT IDirectDrawSurface::Restore() { return 0; }
HRESULT IDirectDrawSurface::SetClipper(IDirectDrawClipper *) { return 0; }
HRESULT IDirectDrawSurface::Unlock(void *) { return 0; }

/* ---- IDirectDrawClipper ---- */
unsigned long IDirectDrawClipper::Release() { return 0; }
HRESULT IDirectDrawClipper::SetHWnd(DWORD, HWND) { return 0; }

int GetClientRect(unsigned long, tagRECT *rc) {
    if (rc) { rc->left = 0; rc->top = 0; rc->right = 1024; rc->bottom = 768; }
    return 1;
}
int SaveBufferToJpgFile24(char *, void *, int, int, int, unsigned int) { return 0; }
void ShutdownGdiplus() {}

