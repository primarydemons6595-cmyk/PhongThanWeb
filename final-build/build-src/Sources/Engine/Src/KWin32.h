//---------------------------------------------------------------------------
// Blade Engine (c) 1999-2000 by Kingsoft
//
// File:	KWin32.h
// Date:	2001.10.10
// Code:	Daphnis
// Desc:	Percompiled header files of Win32 Platform
//---------------------------------------------------------------------------
#ifndef KWin32_H
#define KWin32_H 

#ifdef _STANDALONE
	#define ENGINE_API
	#define _ASSERT(x)
#else
	#ifdef ENGINE_EXPORTS
		#define ENGINE_API __declspec(dllexport)
	#else
		#define ENGINE_API __declspec(dllimport)
	#endif
#endif

#if !defined(__linux) && !defined(__EMSCRIPTEN__)
	#ifdef _STANDALONE
		#include <winsock2.h>
	#endif
	#define _WIN32_WINNT  0x0400
	#include <windows.h>
	#define DIRECTINPUT_VERSION 0x800
//---------------------------------------------------------------------------
//---------------------------------------------------------------------------
	#if _MSC_VER > 1000
	#pragma once
	#endif // _MSC_VER > 1000
        #include <windows.h>
        #include <mmsystem.h>
        #include <dsound.h>
        #include <dinput.h>
        #include <ddraw.h>
#else
        #define LONG long
		#define INT int
		#define LPINT int *
        #define HWND unsigned long
        #define HANDLE unsigned long
        #define LPSTR char *
        #define LPTSTR char *
        #define LPCSTR const char *
		#define LPCTSTR const char *
        #define DWORD unsigned long
        typedef void *LPVOID;
        typedef void *PVOID;
        #define BOOL int
        #define TRUE 1
        #define FALSE 0
        #define BYTE unsigned char
        #define WORD unsigned short
	#define UINT unsigned int
	#define PBYTE unsigned char *
	#define LPBYTE unsigned char *
        #define LONG long
#define IN
#define OUT
typedef struct tagRECT
{
    LONG    left;
    LONG    top;
    LONG    right;
    LONG    bottom;
} RECT, *LPRECT;

typedef struct tagPOINT
{
    LONG  x;
    LONG  y;
} POINT, *PPOINT;

typedef struct _GUID {          // size is 16
    DWORD Data1;
    WORD   Data2;
    WORD   Data3;
    BYTE  Data4[8];
} GUID;

#define MAX_PATH 300
#define CALLBACK

#if defined(__EMSCRIPTEN__)
//---------------------------------------------------------------------------
// PtWeb step4: minimal Win32/DirectDraw type stubs for Emscripten.
// Syntax/shim level only: declarations, no behaviour. The web build never
// calls real DirectDraw (present goes through PtWebPresent, step2); these
// types exist so Engine headers that mention DirectDraw can compile.
//---------------------------------------------------------------------------
typedef long HRESULT;
typedef POINT *LPPOINT;
typedef const RECT *LPCRECT;
typedef WORD *LPWORD;
typedef BOOL *LPBOOL;
typedef HANDLE HINSTANCE;
typedef HANDLE HMODULE;
typedef unsigned long HDC;
typedef unsigned long HBITMAP;
typedef unsigned long HFONT;
typedef unsigned long HPEN;
typedef unsigned long HBRUSH;
typedef unsigned long HCURSOR;
typedef unsigned long HICON;
typedef unsigned long HMENU;
typedef unsigned long HRGN;
typedef unsigned long HGDIOBJ;
typedef long LPARAM;
typedef unsigned int WPARAM;
typedef long LRESULT;
typedef int (CALLBACK *FARPROC)();
#define S_OK ((HRESULT)0)
#define E_FAIL ((HRESULT)0x80004005L)
#define DD_OK S_OK
#define DDLOCK_WAIT 0x00000001
#define DDBLT_WAIT 0x01000000
#define DDFLIP_WAIT 0x00000001
typedef struct _DDPIXELFORMAT {
    DWORD dwSize;
    DWORD dwFlags;
    DWORD dwFourCC;
    DWORD dwRGBBitCount;
    DWORD dwRBitMask;
    DWORD dwGBitMask;
    DWORD dwBBitMask;
    DWORD dwRGBAlphaBitMask;
} DDPIXELFORMAT;
typedef struct _DDSCAPS {
    DWORD dwCaps;
} DDSCAPS;
typedef struct _DDSURFACEDESC {
    DWORD dwSize;
    DWORD dwFlags;
    DWORD dwHeight;
    DWORD dwWidth;
    long  lPitch;
    DWORD dwBackBufferCount;
    DWORD dwMipMapCount;
    DWORD dwAlphaBitDepth;
    DWORD dwReserved;
    void* lpSurface;
    DDPIXELFORMAT ddpfPixelFormat;
    DDSCAPS ddsCaps;
    DWORD dwTextureStage;
} DDSURFACEDESC;
typedef struct IDirectDraw IDirectDraw;
typedef struct IDirectDrawSurface IDirectDrawSurface;
typedef struct IDirectDrawClipper IDirectDrawClipper;
typedef IDirectDraw* LPDIRECTDRAW;
typedef IDirectDrawSurface* LPDIRECTDRAWSURFACE;
typedef IDirectDrawClipper* LPDIRECTDRAWCLIPPER;
struct IDirectDrawSurface {
    unsigned long AddRef();
    unsigned long Release();
    HRESULT AddAttachedSurface(IDirectDrawSurface*);
    HRESULT Blt(RECT*, IDirectDrawSurface*, RECT*, DWORD, void*);
    HRESULT BltFast(DWORD, DWORD, IDirectDrawSurface*, RECT*, DWORD);
    HRESULT Flip(IDirectDrawSurface*, DWORD);
    HRESULT GetAttachedSurface(DDSCAPS*, IDirectDrawSurface**);
    HRESULT GetSurfaceDesc(DDSURFACEDESC*);
    HRESULT IsLost();
    HRESULT Lock(RECT*, DDSURFACEDESC*, DWORD, HANDLE);
    HRESULT Restore();
    HRESULT SetClipper(IDirectDrawClipper*);
    HRESULT Unlock(void*);
};
struct IDirectDrawClipper {
    unsigned long Release();
    HRESULT SetHWnd(DWORD, HWND);
};
struct IDirectDraw {
    unsigned long Release();
    HRESULT CreateClipper(DWORD, IDirectDrawClipper**, void*);
    HRESULT CreateSurface(DDSURFACEDESC*, IDirectDrawSurface**, void*);
    HRESULT GetDisplayMode(DDSURFACEDESC*);
    HRESULT RestoreDisplayMode();
    HRESULT SetCooperativeLevel(HWND, DWORD);
    HRESULT SetDisplayMode(DWORD, DWORD, DWORD);
    HRESULT WaitForVerticalBlank(DWORD, HANDLE);
    HRESULT FlipToGDISurface();
    HRESULT GetGDISurface(IDirectDrawSurface**);
    HRESULT GetCaps(void*, void*);
    HRESULT GetVerticalBlankStatus(int*);
    HRESULT EnumDisplayModes(DWORD, DDSURFACEDESC*, void*, void*);
};

// --- PtWeb step4 round2: GDI + DDBLTFX + SEH stubs (from real KCanvas errors) ---
typedef struct tagBITMAPINFOHEADER {
    DWORD biSize;
    long  biWidth;
    long  biHeight;
    WORD  biPlanes;
    WORD  biBitCount;
    DWORD biCompression;
    DWORD biSizeImage;
    long  biXPelsPerMeter;
    long  biYPelsPerMeter;
    DWORD biClrUsed;
    DWORD biClrImportant;
} BITMAPINFOHEADER;
typedef struct tagRGBQUAD {
    BYTE rgbBlue;
    BYTE rgbGreen;
    BYTE rgbRed;
    BYTE rgbReserved;
} RGBQUAD;
typedef struct tagBITMAPINFO {
    BITMAPINFOHEADER bmiHeader;
    RGBQUAD bmiColors[1];
} BITMAPINFO;
#define BI_RGB 0
#define DIB_RGB_COLORS 0
#define SRCCOPY 0x00CC0020
#define COLORONCOLOR 3
#define HALFTONE 4
#define GDI_ERROR (-1)
int SaveDC(HDC);
BOOL RestoreDC(HDC, int);
int SetStretchBltMode(HDC, int);
BOOL SetBrushOrgEx(HDC, int, int, LPPOINT);
int StretchDIBits(HDC, int, int, int, int, int, int, int, int, const void*, const BITMAPINFO*, unsigned int, DWORD);
HDC GetDC(HWND);
int ReleaseDC(HWND, HDC);
BOOL GetClientRect(HWND, LPRECT);
BOOL IsIconic(HWND);
BOOL IsBadReadPtr(const void*, unsigned int);
typedef struct _DDBLTFX {
    DWORD dwSize;
    DWORD dwDDFX;
    DWORD dwROP;
    DWORD dwDDROP;
    DWORD dwRotationAngle;
    DWORD dwZBufferOpCode;
    DWORD dwZBufferLow;
    DWORD dwZBufferHigh;
    DWORD dwZBufferBaseDest;
    DWORD dwZDestConstBitDepth;
    DWORD dwZDestConst;
    DWORD dwZSrcConstBitDepth;
    DWORD dwZSrcConst;
    DWORD dwAlphaEdgeBlendBitDepth;
    DWORD dwAlphaEdgeBlend;
    DWORD dwReserved;
    DWORD dwAlphaDestConstBitDepth;
    DWORD dwAlphaDestConst;
    DWORD dwAlphaSrcConstBitDepth;
    DWORD dwAlphaSrcConst;
    DWORD dwFillColor;
    DWORD dwFillDepth;
    DWORD dwFillPixel;
    DWORD dwConstFPS;
} DDBLTFX;
#define DDBLT_COLORFILL 0x00000400
// SEH -> C++ exception syntax shim. NOTE: semantics differ (catches C++
// exceptions, not hardware faults); on the web the RLE validator's length
// checks are the real protection. Kept syntax-compatible only.
#define EXCEPTION_EXECUTE_HANDLER 1
#define EXCEPTION_CONTINUE_SEARCH 0
#define EXCEPTION_CONTINUE_EXECUTION (-1)
#define __try try
#define __except(x) catch(...)
DWORD GetLastError();
#define DDERR_SURFACELOST ((HRESULT)0x887601C2L)
typedef struct tagSIZE {
    long cx;
    long cy;
} SIZE, *LPSIZE;
// PtWeb final-build (copy only): full no-op DirectSound/DirectInput
// interface stubs so the sound/input TUs compile for the web build.
// Sound is phase D: every method succeeds silently, buffers are static
// dummies. The web runtime never hears audio from these.
struct IDirectSoundNotify {
    long SetNotificationPositions(unsigned long, const void*) { return 0; }
    unsigned long AddRef() { return 1; }
    unsigned long Release() { return 0; }
};
struct IDirectSoundBuffer {
    long Play(unsigned long, unsigned long, unsigned long) { return 0; }
    long Stop() { return 0; }
    long SetVolume(long) { return 0; }
    long SetPan(long) { return 0; }
    long SetFrequency(unsigned long) { return 0; }
    long SetCurrentPosition(unsigned long) { return 0; }
    long GetCurrentPosition(unsigned long* a, unsigned long* b) { if (a) *a = 0; if (b) *b = 0; return 0; }
    long GetStatus(unsigned long* s) { if (s) *s = 0; return 0; }
    long Lock(unsigned long, unsigned long, void** p1, unsigned long* n1, void** p2, unsigned long* n2, unsigned long) {
        static unsigned char s_silence[65536];
        if (p1) *p1 = s_silence; if (n1) *n1 = 65536; if (p2) *p2 = 0; if (n2) *n2 = 0; return 0; }
    long Unlock(void*, unsigned long, void*, unsigned long) { return 0; }
    long Restore() { return 0; }
    long SetFormat(const void*) { return 0; }
    long QueryInterface(const GUID& , void** pp) { static IDirectSoundNotify s_notify; if (pp) *pp = &s_notify; return 0; }
    unsigned long AddRef() { return 1; }
    unsigned long Release() { return 0; }
};
typedef IDirectSoundBuffer* LPDIRECTSOUNDBUFFER;
struct IDirectSound {
    long CreateSoundBuffer(const void*, IDirectSoundBuffer** pp, void*) { static IDirectSoundBuffer s_buf; if (pp) *pp = &s_buf; return 0; }
    long SetCooperativeLevel(unsigned long, unsigned long) { return 0; }
    long DuplicateSoundBuffer(IDirectSoundBuffer*, IDirectSoundBuffer** pp) { static IDirectSoundBuffer s_buf; if (pp) *pp = &s_buf; return 0; }
    long GetCaps(void*) { return 0; }
    long Compact() { return 0; }
    unsigned long AddRef() { return 1; }
    unsigned long Release() { return 0; }
};
typedef IDirectSound* LPDIRECTSOUND;
static inline long DirectSoundCreate(const void*, IDirectSound** pp, void*) { static IDirectSound s_ds; if (pp) *pp = &s_ds; return 0; }
#define DS_OK ((long)0)
#define DSSCL_NORMAL 1
#define DSBCAPS_PRIMARYBUFFER 0x00000001
struct IDirectInputDevice8 {
    long Unacquire() { return 0; }
    long Acquire() { return 0; }
    long SetDataFormat(const void*) { return 0; }
    long SetCooperativeLevel(unsigned long, unsigned long) { return 0; }
    long GetDeviceState(unsigned long, void*) { return 0; }
    long GetDeviceData(unsigned long, void*, unsigned long* n, unsigned long) { if (n) *n = 0; return 0; }
    long SetProperty(const void*, const void*) { return 0; }
    unsigned long AddRef() { return 1; }
    unsigned long Release() { return 0; }
};
struct IDirectInput8 {
    long CreateDevice(const GUID&, IDirectInputDevice8** pp, void*) { static IDirectInputDevice8 s_dev; if (pp) *pp = &s_dev; return 0; }
    unsigned long AddRef() { return 1; }
    unsigned long Release() { return 0; }
};
typedef IDirectInput8* LPDIRECTINPUT8;
typedef IDirectInputDevice8* LPDIRECTINPUTDEVICE8;
static const int c_dfDIMouse = 0;
static const int c_dfDIKeyboard = 0;
#define PTWEB_DINPUT_TYPES 1
static const GUID IID_IDirectSoundNotify = {0xB0210783, 0x89CD, 0x11D0, {0xAF, 0x08, 0x00, 0xA0, 0xC9, 0x25, 0xCD, 0x16}};
static const GUID IID_IDirectInput8 = {0xBF798031, 0x483A, 0x4DA2, {0xAA, 0x99, 0x5D, 0x64, 0xED, 0x36, 0x97, 0x00}};
static const GUID GUID_SysKeyboard = {0x6F1D2B61, 0xD5A0, 0x11CF, {0xBF, 0xC7, 0x44, 0x45, 0x53, 0x54, 0x00, 0x00}};
static const GUID GUID_SysMouse = {0x6F1D2B60, 0xD5A0, 0x11CF, {0xBF, 0xC7, 0x44, 0x45, 0x53, 0x54, 0x00, 0x00}};
static inline long DirectInputCreateEx(unsigned long, unsigned long, const GUID&, void** pp, void*) { static IDirectInput8 s_di; if (pp) *pp = &s_di; return 0; }
static inline long DirectInput8Create(unsigned long h, unsigned long ver, const GUID& riid, void** pp, void* unk) { return DirectInputCreateEx(h, ver, riid, pp, unk); }
typedef int *PINT;
typedef struct tagOFN {
    DWORD lStructSize;
    HWND hwndOwner;
    HINSTANCE hInstance;
    LPCSTR lpstrFilter;
    LPSTR lpstrCustomFilter;
    DWORD nMaxCustFilter;
    DWORD nFilterIndex;
    LPSTR lpstrFile;
    DWORD nMaxFile;
    LPSTR lpstrFileTitle;
    DWORD nMaxFileTitle;
    LPCSTR lpstrInitialDir;
    LPCSTR lpstrTitle;
    DWORD Flags;
    WORD nFileOffset;
    WORD nFileExtension;
    LPCSTR lpstrDefExt;
    LPARAM lCustData;
    void* lpfnHook;
    LPCSTR lpTemplateName;
} OPENFILENAME, *LPOPENFILENAME;
#include <sys/time.h>
typedef struct _PtCriticalSectionStub { void* opaque[8]; } CRITICAL_SECTION;
static void InitializeCriticalSection(CRITICAL_SECTION*) {}
static void DeleteCriticalSection(CRITICAL_SECTION*) {}
static void EnterCriticalSection(CRITICAL_SECTION*) {}
static void LeaveCriticalSection(CRITICAL_SECTION*) {}

// --- PtWeb phase A: minimal COM shim (replaces <objbase.h> on web) ---
// Only what Headers/IClient.h-style interface headers and the client
// factory code use. RainbowInterface.h (web branch) includes this header
// instead of <windows.h>, so these definitions are in scope before any
// DECLARE_INTERFACE_ block is parsed. GUIDs are defined per-TU (static);
// equality is by value (memcmp), which is all the code relies on.
#include <string.h>
typedef void VOID;
typedef unsigned long ULONG;
typedef GUID IID;
typedef const IID& REFIID;
#define E_POINTER ((HRESULT)0x80004003L)
#define E_NOINTERFACE ((HRESULT)0x80004002L)
#define E_OUTOFMEMORY ((HRESULT)0x8007000EL)
#define PURE = 0
#define STDAPI extern "C" HRESULT
#define STDMETHODCALLTYPE
struct IUnknown {
    virtual HRESULT QueryInterface(REFIID riid, void** ppv) = 0;
    virtual ULONG AddRef() = 0;
    virtual ULONG Release() = 0;
};
inline bool operator==(const GUID& a, const GUID& b)
{ return memcmp(&a, &b, sizeof(GUID)) == 0; }
inline bool operator!=(const GUID& a, const GUID& b)
{ return !(a == b); }
#define DECLARE_INTERFACE_(iface, base) struct iface : public base
#define DECLARE_INTERFACE(iface) struct iface : public IUnknown
#define STDMETHOD(method) virtual HRESULT method
#define STDMETHOD_(type, method) virtual type method
#define STDMETHODIMP HRESULT
#define STDMETHODIMP_(type) type
#define DEFINE_GUID(name, l, w1, w2, b1, b2, b3, b4, b5, b6, b7, b8) \
    static const GUID name = { l, w1, w2, { b1, b2, b3, b4, b5, b6, b7, b8 } }
// {00000000-0000-0000-C000-000000000046} -- from objbase.h on Win32.
DEFINE_GUID(IID_IUnknown, 0x00000000, 0x0000, 0x0000, 0xC0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x46);
#endif // __EMSCRIPTEN__
#include <stdarg.h> 

#define ZeroMemory(x,y) memset(x, 0, y)
#define max(a,b)            (((a) > (b)) ? (a) : (b))
#define min(a,b)            (((a) < (b)) ? (a) : (b))
#define FILE_CURRENT	1
#define FILE_END		2
#define FILE_BEGIN		0

#include <pthread.h>
#define MAKEWORD(a, b)      ((WORD)(((BYTE)(a)) | ((WORD)((BYTE)(b))) << 8))
#define MAKELONG(a, b)      ((LONG)(((WORD)(a)) | ((DWORD)((WORD)(b))) << 16))
#define LOWORD(l)           ((WORD)(l))
#define HIWORD(l)           ((WORD)(((DWORD)(l) >> 16) & 0xFFFF))
#define LOBYTE(w)           ((BYTE)(w))
#define HIBYTE(w)           ((BYTE)(((WORD)(w) >> 8) & 0xFF))

#ifdef WIN32
	#define SUCCEEDED(x)		((x) > 0)
#else
	#define SUCCEEDED(x)		((long)x >= 0)
#endif


#include <unistd.h>
#define __stdcall
#define LPDWORD unsigned long *
#define SOCKET_ERROR -1
#endif
//---------------------------------------------------------------------------
// Insert your headers here
#define WIN32_LEAN_AND_MEAN		// Exclude rarely-used stuff from Windows headers
//---------------------------------------------------------------------------
#include <stdio.h>
#include <stdlib.h>
#if !defined(__linux) && !defined(_STANDALONE) && !defined(__EMSCRIPTEN__)
#include "PtRelease.h"
#endif


#ifndef ITOA
#define ITOA(NUMBER)  #NUMBER
#endif

#ifndef __TEXT_LINE__
#define __TEXT_LINE__(LINE) ITOA(LINE)
#endif

#ifndef KSG_ATTENTION
#define KSG_ATTENTION(MSG) __FILE__"("__TEXT_LINE__(__LINE__)") : ATTENTION "#MSG
#endif


//---------------------------------------------------------------------------
#endif
