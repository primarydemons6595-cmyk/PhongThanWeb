#pragma once
/* Force-included (-include) compat for the Emscripten build only.
   Fills gaps in the project's KWin32.h stub section: pointer typedefs,
   a few structs, window-message constants and itoa. */
#include <string.h>
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
#include <sys/stat.h>
#include <sys/types.h>
#ifndef PTWEB_WINDOWS_STUB_EXTRA
#define PTWEB_WINDOWS_STUB_EXTRA
typedef unsigned long DWORD;
typedef unsigned short WORD;
typedef DWORD *PDWORD;
typedef WORD *PWORD;
typedef struct _FILETIME { DWORD dwLowDateTime; DWORD dwHighDateTime; } FILETIME, *PFILETIME, *LPFILETIME;
#include <ctype.h>
typedef unsigned char _TUCHAR;
typedef char _TCHAR;
#ifndef E_NOTIMPL
#define E_NOTIMPL ((HRESULT)0x80004001L)
#endif
#ifndef E_OUTOFMEMORY
#define E_OUTOFMEMORY ((HRESULT)0x8007000EL)
#endif
#ifndef E_INVALIDARG
#define E_INVALIDARG ((HRESULT)0x80070057L)
#endif
#ifndef E_POINTER
#define E_POINTER ((HRESULT)0x80004003L)
#endif
#define _istalpha isalpha
#define _istalnum isalnum
#define _istdigit isdigit
#define _istspace isspace
#define _istupper isupper
#define _istlower islower
#define _totupper toupper
#define _totlower tolower
#define _tcschr strchr
#define _tcsspn strspn
#define _tcscspn strcspn
#define _tcsrchr strrchr
#define _tcsstr strstr
#define _tcslen strlen
#define _tcscpy strcpy
#define _tcsncpy strncpy
#define _tcscat strcat
#define _tcscmp strcmp
#define _tcsncmp strncmp
#define _tcsicmp strcmp
#define _tcstok strtok
#define _ttoi atoi
#define _tcsdup strdup
#define _istleadbyte(c) (0)
#define PTWEB_COMPAT_TYPES 1
typedef struct _SYSTEMTIME { WORD wYear, wMonth, wDayOfWeek, wDay, wHour, wMinute, wSecond, wMilliseconds; } SYSTEMTIME, *PSYSTEMTIME, *LPSYSTEMTIME;
typedef struct _WAVEFORMATEX { WORD wFormatTag; WORD nChannels; DWORD nSamplesPerSec; DWORD nAvgBytesPerSec; WORD nBlockAlign; WORD wBitsPerSample; WORD cbSize; } WAVEFORMATEX, *PWAVEFORMATEX, *LPWAVEFORMATEX;
#define WAVE_FORMAT_PCM 1
typedef struct tagBITMAPFILEHEADER { WORD bfType; DWORD bfSize; WORD bfReserved1; WORD bfReserved2; DWORD bfOffBits; } BITMAPFILEHEADER, *PBITMAPFILEHEADER;
typedef struct _DSBPOSITIONNOTIFY { DWORD dwOffset; unsigned long hEventNotify; } DSBPOSITIONNOTIFY, *LPDSBPOSITIONNOTIFY;
struct IDirectSoundNotify;
typedef IDirectSoundNotify *LPDIRECTSOUNDNOTIFY;
typedef void *LPUNKNOWN;
typedef void *LPSECURITY_ATTRIBUTES;
typedef unsigned int PTWEB_SOCKET_T;
#define WM_MOUSEMOVE 0x0200
#define WM_LBUTTONDOWN 0x0201
#define WM_LBUTTONUP 0x0202
#define WM_LBUTTONDBLCLK 0x0203
#define WM_RBUTTONDOWN 0x0204
#define WM_RBUTTONUP 0x0205
#define WM_RBUTTONDBLCLK 0x0206
#define WM_MBUTTONDOWN 0x0207
#define WM_MBUTTONUP 0x0208
#define WM_MOUSEWHEEL 0x020A
#define WM_MOUSEHOVER 0x02A1
#define WM_MOUSELEAVE 0x02A3
#define WM_KEYDOWN 0x0100
#define WM_KEYUP 0x0101
#define WM_CHAR 0x0102
#define WM_SYSKEYDOWN 0x0104
#define WM_SYSKEYUP 0x0105
#define WM_SYSCHAR 0x0106
#define WM_IME_CHAR 0x0286
#define WM_IME_COMPOSITION 0x010F
#define WM_IME_STARTCOMPOSITION 0x010D
#define WM_IME_ENDCOMPOSITION 0x010E
#define WM_COMMAND 0x0111
#define WM_TIMER 0x0113
#define WM_PAINT 0x000F
#define WM_CLOSE 0x0010
#define WM_DESTROY 0x0002
#define WM_QUIT 0x0012
#define WM_USER 0x0400
#define VK_ESCAPE 0x1B
#define VK_RETURN 0x0D
#define VK_SHIFT 0x10
#define VK_CONTROL 0x11
#define VK_MENU 0x12
#define VK_SPACE 0x20
#define VK_BACK 0x08
#define VK_TAB 0x09
#define VK_DELETE 0x2E
#define VK_HOME 0x24
#define VK_END 0x23
#define VK_PRIOR 0x21
#define VK_NEXT 0x22
#define VK_LEFT 0x25
#define VK_UP 0x26
#define VK_RIGHT 0x27
#define VK_DOWN 0x28
#define VK_F1 0x70
#endif

typedef char TCHAR;
#ifndef _T
#define _T(x) x
#endif
typedef unsigned int SOCKET;
struct WSADATA { unsigned short wVersion, wHighVersion; char szDescription[257]; char szSystemStatus[129]; unsigned short iMaxSockets, iMaxUdpDg; char *lpVendorInfo; };

struct _D3DCAPS9;
typedef struct _D3DCAPS9 D3DCAPS9;
struct IDirect3DStateBlock9 { long Apply() { return 0; } long Capture() { return 0; } unsigned long AddRef() { return 1; } unsigned long Release() { return 0; } };
typedef IDirect3DStateBlock9 *LPDIRECT3DSTATEBLOCK9;
struct IDirect3DTexture9 { unsigned long AddRef() { return 1; } unsigned long Release() { return 0; } long GetLevelDesc(unsigned int, void *) { return -1; } long LockRect(unsigned int, void *, const void *, unsigned long) { return -1; } long UnlockRect(unsigned int) { return 0; } };
struct IDirect3DSurface9 { unsigned long AddRef() { return 1; } unsigned long Release() { return 0; } long GetDesc(void *) { return -1; } long LockRect(void *, const void *, unsigned long) { return -1; } long UnlockRect() { return 0; } };
struct IDirect3DDevice9 {
    long GetDeviceCaps(D3DCAPS9 *caps) { (void)caps; return -1; }
    long CreateStateBlock(int, IDirect3DStateBlock9 **pp) { static IDirect3DStateBlock9 s; if (pp) *pp = &s; return 0; }
    long BeginStateBlock() { return 0; }
    long EndStateBlock(IDirect3DStateBlock9 **pp) { static IDirect3DStateBlock9 s; if (pp) *pp = &s; return 0; }
    long SetRenderState(unsigned long, unsigned long) { return 0; }
    long GetRenderState(unsigned long, unsigned long *v) { if (v) *v = 0; return 0; }
    long SetTextureStageState(unsigned long, unsigned long, unsigned long) { return 0; }
    long SetSamplerState(unsigned long, unsigned long, unsigned long) { return 0; }
    long SetTexture(unsigned long, void *) { return 0; }
    long SetFVF(unsigned long) { return 0; }
    long DrawPrimitiveUP(int, unsigned int, const void *, unsigned int) { return 0; }
    long CreateTexture(unsigned int, unsigned int, unsigned int, unsigned long, int, int, IDirect3DTexture9 **pp, void *) { static IDirect3DTexture9 s; if (pp) *pp = &s; return 0; }
    unsigned long AddRef() { return 1; }
    unsigned long Release() { return 0; }
};
typedef IDirect3DDevice9 *LPDIRECT3DDEVICE9;
typedef IDirect3DTexture9 *LPDIRECT3DTEXTURE9;
typedef IDirect3DSurface9 *LPDIRECT3DSURFACE9;
typedef struct tagBITMAPINFOHEADER *PBITMAPINFOHEADER;
#define FAILED(hr) ((hr) < 0)
#define SUCCEEDED(hr) ((hr) >= 0)
#ifndef INFINITE
#define INFINITE 0xFFFFFFFF
#endif
#ifdef __cplusplus
extern "C" {
#endif
unsigned long GetTickCount(void);
int MulDiv(int a, int b, int c);
char *lstrcpyn(char *d, const char *s, int n);
#ifdef __cplusplus
}
#endif
#define stricmp strcasecmp
#define _stricmp strcasecmp
#define strnicmp strncasecmp
#define _tcscmp strcmp
#define _tcsicmp strcasecmp
#define _tcslen strlen
#define _tcscpy strcpy
#define _tcscat strcat
#include <strings.h>


typedef long *PLONG;
typedef unsigned long ULONG_PTR;
typedef struct _OVERLAPPED { ULONG_PTR Internal, InternalHigh; DWORD Offset, OffsetHigh; void *hEvent; } OVERLAPPED, *LPOVERLAPPED;
typedef struct _DSBUFFERDESC { DWORD dwSize, dwFlags, dwBufferBytes, dwReserved; LPWAVEFORMATEX lpwfxFormat; } DSBUFFERDESC, *LPDSBUFFERDESC;
#ifndef interface
#define interface struct
#endif
#define INVALID_SOCKET ((SOCKET)~0)
#define WAIT_OBJECT_0 0
#define FILE_ATTRIBUTE_DIRECTORY 0x10
#define _snprintf snprintf
#define strcmpi strcasecmp
#define _strnicmp strncasecmp
#ifdef __cplusplus
extern "C" {
#endif
short GetKeyState(int nVirtKey);
long InterlockedExchange(long *target, long value);
long InterlockedIncrement(long *target);
long InterlockedDecrement(long *target);
unsigned long GetProcAddress(unsigned long hModule, const char *name);
unsigned long LoadLibraryA(const char *name);
unsigned long timeGetTime(void);
unsigned long GetFileAttributesA(const char *name);
int SetEvent(unsigned long h);
int ResetEvent(unsigned long h);
#ifdef __cplusplus
}
void CoreDataChanged(unsigned int uDataId, unsigned int uParam, int nParam);
#endif
#define LoadLibrary LoadLibraryA


#ifndef WINAPI
#define WINAPI
#endif
#ifndef CALLBACK
#define CALLBACK
#endif
#define INVALID_HANDLE_VALUE ((unsigned long)-1)
#define WAIT_TIMEOUT 258
typedef struct _WSABUF { unsigned long len; char *buf; } WSABUF, *LPWSABUF;
#ifdef __cplusplus
extern "C" {
#endif
long InterlockedCompareExchange(long *target, long exchange, long comparand);
unsigned int GetPrivateProfileIntA(const char *app, const char *key, int def, const char *file);
unsigned long GetPrivateProfileStringA(const char *app, const char *key, const char *def, char *out, unsigned long size, const char *file);
unsigned long GetModuleFileNameA(unsigned long hModule, char *buf, unsigned long size);
unsigned long GetCurrentProcessId(void);
int CloseHandle(unsigned long h);
int ScreenToClient(unsigned long hwnd, void *pt);
void SetCurrentDirectoryA(const char *path);
int WSAStartup(unsigned short ver, struct WSADATA *data);
#ifdef __cplusplus
}
#endif


typedef const wchar_t *LPCWSTR;
typedef struct _WIN32_FILE_ATTRIBUTE_DATA { DWORD dwFileAttributes; FILETIME ftCreationTime, ftLastAccessTime, ftLastWriteTime; DWORD nFileSizeHigh, nFileSizeLow; } WIN32_FILE_ATTRIBUTE_DATA, *LPWIN32_FILE_ATTRIBUTE_DATA;
typedef struct _WIN32_FIND_DATA { DWORD dwFileAttributes; FILETIME ftCreationTime, ftLastAccessTime, ftLastWriteTime; DWORD nFileSizeHigh, nFileSizeLow, dwReserved0, dwReserved1; char cFileName[260]; char cAlternateFileName[14]; } WIN32_FIND_DATA, *LPWIN32_FIND_DATA;
typedef struct sockaddr { unsigned short sa_family; char sa_data[14]; } sockaddr;
typedef struct sockaddr_in { short sin_family; unsigned short sin_port; struct { unsigned long s_addr; } sin_addr; char sin_zero[8]; } sockaddr_in;
typedef struct _WSANETWORKEVENTS { long lNetworkEvents; int iErrorCode[10]; } WSANETWORKEVENTS, *LPWSANETWORKEVENTS;
#define GetFileExInfoStandard 0
#define FILE_ATTRIBUTE_REPARSE_POINT 0x400
#define FILE_ATTRIBUTE_NORMAL 0x80
#define FILE_ATTRIBUTE_ARCHIVE 0x20
#define FILE_ATTRIBUTE_READONLY 0x1
#define FILE_ATTRIBUTE_HIDDEN 0x2
#define FILE_ATTRIBUTE_SYSTEM 0x4
#define SD_BOTH 2
#define MB_OK 0
#define lstrcpynA lstrcpyn
#ifdef __cplusplus
extern "C" {
#endif
void Sleep(unsigned long ms);
unsigned long FreeLibrary(unsigned long h);
unsigned long CreateEvent(void *sec, int manualReset, int initialState, const char *name);
void GetLocalTime(SYSTEMTIME *st);
unsigned long FindClose(unsigned long h);
unsigned long mciSendStringA(const char *cmd, char *ret, unsigned int len, unsigned long hwnd);
int GetFileAttributesExA(const char *name, int level, void *data);
#ifdef __cplusplus
}
bool PtReleaseEnabled();
#endif


#define _INC_MMSYSTEM
#define MOVEFILE_REPLACE_EXISTING 1
#define MOVEFILE_WRITE_THROUGH 8
typedef sockaddr_in SOCKADDR_IN;
typedef void *WSAEVENT;
#define WSA_WAIT_TIMEOUT 258
#define WSA_WAIT_FAILED 0xFFFFFFFF
#ifdef __cplusplus
extern "C" {
#endif
unsigned long WaitForSingleObject(unsigned long h, unsigned long ms);
unsigned long GetCurrentDirectoryA(unsigned long size, char *buf);
unsigned long FindFirstFileA(const char *pat, void *data);
int FindNextFileA(unsigned long h, void *data);
int DeleteFileA(const char *name);
#ifdef __cplusplus
}
static inline int g_MemComp(const void *a, const void *b, unsigned long n) { return memcmp(a, b, (size_t)n) == 0; }
static inline void *InterlockedCompareExchange(void **dest, void *exchange, void *comparand) {
    return __sync_val_compare_and_swap(dest, comparand, exchange);
}
#endif
#define DeleteFile DeleteFileA


typedef unsigned long *PULONG;
typedef struct hostent { char *h_name; char **h_aliases; int h_addrtype; int h_length; char **h_addr_list; } hostent;
#define SW_SHOWNORMAL 1
#define GENERIC_READ 0x80000000UL
#define GENERIC_WRITE 0x40000000UL
#define FD_READ 1
#define FD_WRITE 2
#define FD_CONNECT 16
#define FD_CLOSE 32
#define FD_READ_BIT 0
#define ERROR_ALREADY_EXISTS 183
#ifdef __cplusplus
extern "C" {
#endif
int GetComputerName(char *buf, unsigned long *size);
struct hostent *gethostbyname(const char *name);
struct ptweb_in_addr { unsigned long s_addr; };

unsigned long inet_addr(const char *cp);
unsigned long GetEnvironmentVariableA(const char *name, char *buf, unsigned long size);
int MoveFileExA(const char *from, const char *to, unsigned long flags);
int SetFileAttributesA(const char *name, unsigned long attrs);
#ifdef __cplusplus
}
#endif
#define GetComputerNameA GetComputerName
#define GetEnvironmentVariable GetEnvironmentVariableA


#define OPEN_EXISTING 3
#define FD_WRITE_BIT 1
#define FD_CONNECT_BIT 4
#define FD_CLOSE_BIT 5
#define SetFileAttributes SetFileAttributesA


struct in_addr { unsigned long s_addr; };
#define WM_MOUSEFIRST 0x0200
#define WM_MOUSELAST 0x0209
#define MK_LBUTTON 0x0001
#define MK_RBUTTON 0x0002
#define MK_SHIFT 0x0004
#define MK_CONTROL 0x0008
#define MK_MBUTTON 0x0010
#define MB_ICONERROR 0x10
#define MB_ICONINFORMATION 0x40
#define MB_ICONEXCLAMATION 0x30
#define CSIDL_DESKTOPDIRECTORY 0x10
#define IDC_ARROW ((unsigned long)32512)
#define RGB(r,g,b) ((unsigned long)((r) | ((g) << 8) | ((b) << 16)))
#define GMEM_MOVEABLE 0x0002
#define VK_LBUTTON 0x01
#define VK_RBUTTON 0x02
#define VK_MBUTTON 0x04
#define OFN_EXPLORER 0x80000
#define OFN_HIDEREADONLY 0x0004
#define OFN_FILEMUSTEXIST 0x1000
#define OFN_PATHMUSTEXIST 0x0800
#define DSBCAPS_CTRLPAN 0x40
#define DSBCAPS_CTRLVOLUME 0x80
#define DSBCAPS_CTRLFREQUENCY 0x20
#define DSBCAPS_STATIC 0x02
#define DSBCAPS_GLOBALFOCUS 0x8000
#define DDERR_DIRECTDRAWALREADYCREATED ((long)0x887600F3)
#define FILE_SHARE_READ 1
#define FILE_SHARE_WRITE 2
#define DIK_ESCAPE 0x01
#define DIK_RETURN 0x1C
#define DIK_LSHIFT 0x2A
#define DIK_RSHIFT 0x36
#define DIK_LCONTROL 0x1D
#define DIK_RCONTROL 0x9D
#define DIK_LMENU 0x38
#define DIK_RMENU 0xB8
#define DIK_SPACE 0x39
#define DIK_UP 0xC8
#define DIK_DOWN 0xD0
#define DIK_LEFT 0xCB
#define DIK_RIGHT 0xCD
typedef void *HGLOBAL;
typedef void *HIMC;
typedef struct _COPYDATASTRUCT { unsigned long dwData; unsigned long cbData; void *lpData; } COPYDATASTRUCT, *PCOPYDATASTRUCT;
typedef struct _MSG { unsigned long hwnd; unsigned int message; unsigned long wParam; long lParam; unsigned long time; long pt_x; long pt_y; } MSG, *LPMSG;
#ifndef _ASSERT
#define _ASSERT(x) ((void)0)
#endif
#ifdef __cplusplus
extern "C" {
#endif
char *inet_ntoa(struct in_addr in);
int gethostname(char *name, unsigned long len);
unsigned long SetCursor(unsigned long h);
int SetCaretPos(int x, int y);
int OpenClipboard(unsigned long h);
int CloseClipboard(void);
unsigned long GetClipboardData(unsigned int fmt);
unsigned long SetClipboardData(unsigned int fmt, unsigned long h);
int EmptyClipboard(void);
unsigned long ShellExecuteA(unsigned long h, const char *op, const char *file, const char *params, const char *dir, int show);
int RemoveDirectoryA(const char *path);
unsigned long GetVersion(void);
unsigned long CreateFileA(const char *name, unsigned long access, unsigned long share, void *sec, unsigned long disp, unsigned long flags, unsigned long tmpl);
int GetFileTime(unsigned long h, void *c, void *a, void *w);
short GetAsyncKeyState(int key);
int CreateDirectoryA(const char *path, void *sec);
unsigned long GetFullPathNameA(const char *file, unsigned long size, char *buf, char **part);
int CompareFileTime(const FILETIME *a, const FILETIME *b);
unsigned long CreateThread(void *sec, unsigned long stack, void *start, void *param, unsigned long flags, unsigned long *tid);
int GetExitCodeThread(unsigned long h, unsigned long *code);
unsigned long FindWindowA(const char *cls, const char *name);
int CopyFileA(const char *from, const char *to, int failIfExists);
unsigned long GetSystemDirectoryA(char *buf, unsigned long size);
int GetCursorPos(void *pt);
int PostMessageA(unsigned long h, unsigned int msg, unsigned long w, long l);
int ClientToScreen(unsigned long h, void *pt);
unsigned long WaitForMultipleObjects(unsigned long n, const unsigned long *hs, int waitAll, unsigned long ms);
long DirectDrawCreate(void *guid, void **pp, void *outer);
int SystemTimeToTzSpecificLocalTime(void *tz, const SYSTEMTIME *in, SYSTEMTIME *out);
int WSACleanup(void);
#ifdef __cplusplus
}
unsigned long PtReleaseNextName(unsigned long cursor, const char *prefix, char *name, unsigned long capacity);
#endif
#define RemoveDirectory RemoveDirectoryA
#define CreateFile CreateFileA
#define CopyFile CopyFileA
#define FindWindow FindWindowA
#define CreateDirectory CreateDirectoryA
#define PostMessage PostMessageA
#define GetModuleFileName GetModuleFileNameA
#define CopyMemory(d,s,n) memcpy((d),(s),(n))


#define WM_APP 0x8000
#define WM_COPYDATA 0x004A
#define VK_SNAPSHOT 0x2C
#define HOTKEYF_SHIFT 1
#define HOTKEYF_CONTROL 2
#define HOTKEYF_ALT 4
#define GHND 0x0042
#define GMEM_FIXED 0
#define STILL_ACTIVE 259
#define DSBCAPS_LOCSOFTWARE 0x00080000
#define DSBCAPS_LOCDEFER 0x00040000
#define DIK_LALT 0x38
#define DIK_RALT 0xB8
#define DDERR_GENERIC ((long)0x80004005L)
#define DDERR_UNSUPPORTED ((long)0x887600F4L)
#define MAKEINTRESOURCE(i) ((char*)(unsigned long)(i))
typedef void *LPTIMECALLBACK;
#ifdef __cplusplus
extern "C" {
#endif
int SHGetSpecialFolderPath(unsigned long h, char *path, int csidl, int create);
void *GlobalAlloc(unsigned int flags, unsigned long size);
void *GlobalLock(void *h);
int GlobalUnlock(void *h);
void *GlobalFree(void *h);
unsigned long SendMessageA(unsigned long h, unsigned int msg, unsigned long w, long l);
int MessageBoxA(unsigned long h, const char *text, const char *caption, unsigned int type);
int FileTimeToLocalFileTime(const FILETIME *in, FILETIME *out);
unsigned long GetFileSize(unsigned long h, unsigned long *high);
int GetOpenFileName(void *ofn);
void *ImmGetContext(unsigned long h);
int WaitMessage(void);
#ifdef __cplusplus
}
#endif
#define SendMessage SendMessageA
#define MessageBox MessageBoxA
#define SetCurrentDirectory SetCurrentDirectoryA


#define DSSCL_PRIORITY 2
#define DSBCAPS_CTRLPOSITIONNOTIFY 0x00010000
#define DSBCAPS_GETCURRENTPOSITION2 0x00020000
#define CS_VREDRAW 0x0001
#define CS_HREDRAW 0x0002
#define CS_DBLCLKS 0x0008
#define NIM_ADD 0
#define NIM_MODIFY 1
#define NIM_DELETE 2
#define NIF_MESSAGE 1
#define NIF_ICON 2
#define NIF_TIP 4
typedef long (*WNDPROC)(unsigned long, unsigned int, unsigned int, long);
typedef struct _WNDCLASS { unsigned int style; WNDPROC lpfnWndProc; int cbClsExtra, cbWndExtra; unsigned long hInstance, hIcon, hCursor, hbrBackground; const char *lpszMenuName; const char *lpszClassName; } WNDCLASS, *LPWNDCLASS;
typedef struct _NOTIFYICONDATAA { unsigned long cbSize, hWnd; unsigned int uID, uFlags, uCallbackMessage; unsigned long hIcon; char szTip[128]; } NOTIFYICONDATAA, *PNOTIFYICONDATAA;
#ifdef __cplusplus
extern "C" {
#endif
unsigned long LoadCursorA(unsigned long h, const char *name);
unsigned long GetTempPathA(unsigned long size, char *buf);
unsigned short RegisterClassA(const WNDCLASS *wc);
unsigned long CreateWindowExA(unsigned long ex, const char *cls, const char *name, unsigned long style, int x, int y, int w, int h, unsigned long parent, unsigned long menu, unsigned long inst, void *param);
long DefWindowProcA(unsigned long h, unsigned int msg, unsigned long w, long l);
int ShowWindow(unsigned long h, int cmd);
int UpdateWindow(unsigned long h);
unsigned long SetFocus(unsigned long h);
void PostQuitMessage(int code);
int InvalidateRect(unsigned long h, const void *rect, int erase);
unsigned long GetDC(unsigned long h);
int ReleaseDC(unsigned long h, unsigned long dc);
#ifdef __cplusplus
}
#endif
#define LoadCursor LoadCursorA
#define GetTempPath GetTempPathA
#define RegisterClass RegisterClassA
#define CreateWindowEx CreateWindowExA
#define DefWindowProc DefWindowProcA


#define CF_TEXT 1
#define LOCALE_USER_DEFAULT 0x0400
#define DSBSTATUS_PLAYING 0x00000001
#define DSBSTATUS_BUFFERLOST 0x00000002
#define DI_OK ((long)0)
#define WS_EX_APPWINDOW 0x00040000
#define TIME_PERIODIC 1
#define TIME_CALLBACK_EVENT_SET 0x0010
#define SW_RESTORE 9
#define D3DCMP_NEVER 1
#define D3DCMP_LESS 2
#define D3DCMP_EQUAL 3
#define D3DCMP_LESSEQUAL 4
#define D3DCMP_GREATER 5
#define D3DCMP_NOTEQUAL 6
#define D3DCMP_GREATEREQUAL 7
#define D3DCMP_ALWAYS 8
typedef struct _D3DCAPS9 { unsigned long DeviceType, AdapterOrdinal, Caps, Caps2, Caps3, PresentationIntervals, CursorCaps, DevCaps, PrimitiveMiscCaps, RasterCaps, ZCmpCaps, SrcBlendCaps, DestBlendCaps, AlphaCmpCaps, ShadeCaps, TextureCaps, TextureFilterCaps, CubeTextureFilterCaps, VolumeTextureFilterCaps, TextureAddressCaps, VolumeTextureAddressCaps, LineCaps, MaxTextureWidth, MaxTextureHeight, MaxVolumeExtent, MaxTextureRepeat, MaxTextureAspectRatio, MaxAnisotropy, MaxVertexW; float MaxVertexShaderConst; unsigned long MaxPointSize_dummy; } D3DCAPS9;
#ifdef __cplusplus
class IServer;
extern IServer *g_pServer;
bool PtReleaseMount();
bool PtReleaseLocate(unsigned long id, const char *name, unsigned long *entry, unsigned long *length);
bool PtReleaseFind(unsigned long id, unsigned long *length);
unsigned long PtReleaseReadEntry(unsigned long entry, unsigned long offset, void *buffer, unsigned long length);
unsigned long PtReleaseReadId(unsigned long id, unsigned long offset, void *buffer, unsigned long length);
static inline void g_MemCopy(void *d, const void *s, unsigned long n) { memcpy(d, s, n); }
extern "C" {
#endif
unsigned int timeKillEvent(unsigned int id);
int WriteFile(unsigned long h, const void *buf, unsigned long n, unsigned long *written, void *ov);
int ReadFile(unsigned long h, void *buf, unsigned long n, unsigned long *read, void *ov);
int ShowCursor(int show);
int SetForegroundWindow(unsigned long h);
char *PathFindFileNameA(const char *path);
int PathRemoveExtensionA(char *path);
unsigned long ImmGetOpenStatus(void *himc);
unsigned long ImmReleaseContext(unsigned long h, void *himc);
unsigned long LoadCursorFromFileA(const char *name);
#ifdef __cplusplus
}
#endif
#define PathFindFileName PathFindFileNameA
#define PathRemoveExtension PathRemoveExtensionA
#define LoadCursorFromFile LoadCursorFromFileA
#define MAKEINTATOM(i) ((char*)(unsigned long)(i))


#define DDERR_INCOMPATIBLEPRIMARY ((long)0x887600E9L)
#define DSBCAPS_STICKYFOCUS 0x00004000
#define DSBPLAY_LOOPING 0x00000001
#ifdef __cplusplus
extern "C" {
#endif
unsigned int GetTempFileNameA(const char *path, const char *prefix, unsigned int unique, char *buf);
int FileTimeToSystemTime(const FILETIME *ft, void *st);
long CallWindowProcA(WNDPROC proc, unsigned long h, unsigned int msg, unsigned int w, long l);
unsigned long GetCurrentThreadId(void);
unsigned long GetModuleHandleA(const char *name);
int GetSaveFileName(void *ofn);
unsigned int timeSetEvent(unsigned int delay, unsigned int res, LPTIMECALLBACK cb, unsigned long user, unsigned int event);
int GetMessage(void *msg, unsigned long h, unsigned int min, unsigned int max);
int SetCursorPos(int x, int y);
unsigned long LoadIconA(unsigned long h, const char *name);
unsigned long LoadIconA2(unsigned long h, unsigned long id);
unsigned long LoadCursorA2(unsigned long h, unsigned long id);
#ifdef __cplusplus
}
static inline void *GlobalLock(unsigned long h) { return GlobalLock((void*)h); }
static inline unsigned long SetClipboardData(unsigned int fmt, void *h) { return SetClipboardData(fmt, (unsigned long)(size_t)h); }
static inline int GlobalUnlock(unsigned long h) { return GlobalUnlock((void*)h); }
#endif
#define GetTempFileName GetTempFileNameA
#define GetModuleHandle GetModuleHandleA
#define GetCurrentDirectory GetCurrentDirectoryA
#define LoadIcon LoadIconA
#define INADDR_BROADCAST 0xffffffffUL


#define GCL_HICON (-14)
#define CREATE_SUSPENDED 4
#define CREATE_ALWAYS 2
#define OPEN_ALWAYS 4
#define DDERR_INVALIDDIRECTDRAWGUID ((long)0x887600E8L)
#define DDSCL_FULLSCREEN 0x00000001
#define DDSCL_ALLOWREBOOT 0x00000002
#define DDSCL_NOWINDOWCHANGES 0x00000004
#define DDSCL_NORMAL 0x00000008
#define DDSCL_EXCLUSIVE 0x00000010
#define DDSCL_ALLOWMODEX 0x00000040
#define DDSD_CAPS 0x00000001
#define DDSD_HEIGHT 0x00000002
#define DDSD_WIDTH 0x00000004
#define DDSD_PITCH 0x00000008
#define DDSD_BACKBUFFERCOUNT 0x00000020
#define DDSD_ZBUFFERBITDEPTH 0x00000040
#define DDSD_ALPHABITDEPTH 0x00000080
#define DDSD_PIXELFORMAT 0x00001000
#define DDSD_ALL 0x00001FE7
#define DDSCAPS_COMPLEX 0x00000008
#define DDSCAPS_FLIP 0x00000010
#define DDSCAPS_FRONTBUFFER 0x00000020
#define DDSCAPS_OFFSCREENPLAIN 0x00000040
#define DDSCAPS_PRIMARYSURFACE 0x00000200
#define DDSCAPS_SYSTEMMEMORY 0x00000800
#define DDSCAPS_VIDEOMEMORY 0x00004000
#define DDSCAPS_BACKBUFFER 0x00004001
#define DDPF_ALPHAPIXELS 0x00000001
#define DDPF_RGB 0x00000040
#define DDWAITVB_BLOCKBEGIN 0x00000001
#define DDWAITVB_BLOCKBEGINEVENT 0x00000002
#define DDWAITVB_BLOCKEND 0x00000004
#define _fileno fileno
#ifdef __cplusplus
extern "C" {
#endif
int GetDateFormat(unsigned long lcid, unsigned long flags, const void *date, const char *fmt, char *buf, int size);
long DispatchMessageA(const void *msg);
#ifdef __cplusplus
}
#endif
#define DispatchMessage DispatchMessageA


#define VK_NUMPAD0 0x60
#define VK_NUMPAD1 0x61
#define VK_NUMPAD2 0x62
#define VK_NUMPAD3 0x63
#define VK_NUMPAD4 0x64
#define VK_NUMPAD5 0x65
#define VK_NUMPAD6 0x66
#define VK_NUMPAD7 0x67
#define VK_NUMPAD8 0x68
#define VK_NUMPAD9 0x69
#define VK_MULTIPLY 0x6A
#define VK_ADD 0x6B
#define VK_SUBTRACT 0x6D
#define VK_DECIMAL 0x6E
#define VK_DIVIDE 0x6F
#define HOTKEYF_EXT 8
#define BLACK_BRUSH 4
#define WHITE_BRUSH 0
#define GRAY_BRUSH 2
#define DDERR_INVALIDMODE ((long)0x887600EAL)
#define D3DPCMPCAPS_NEVER 0x00000001
#define D3DPCMPCAPS_LESS 0x00000002
#define D3DPCMPCAPS_EQUAL 0x00000004
#define D3DPCMPCAPS_LESSEQUAL 0x00000008
#define D3DPCMPCAPS_GREATER 0x00000010
#define D3DPCMPCAPS_NOTEQUAL 0x00000020
#define D3DPCMPCAPS_GREATEREQUAL 0x00000040
#define D3DPCMPCAPS_ALWAYS 0x00000080
#define D3DFMT_A4R4G4B4 26
#define D3DFMT_A8R8G8B8 21
#define D3DFMT_X8R8G8B8 22
#define D3DFMT_R5G6B5 23
#define D3DFMT_X1R5G5B5 24
#define D3DFMT_A1R5G5B5 25
#define _read read
#define _write write
#ifdef __cplusplus
extern "C" {
#endif
unsigned long GetClassLongA(unsigned long h, int index);
unsigned long ImmSetOpenStatus(void *himc, unsigned long open);
#ifdef __cplusplus
}
static inline unsigned long LoadCursorA(unsigned long h, unsigned long id) { return LoadCursorA(h, (const char*)(unsigned long)id); }
#endif
#define GetClassLong GetClassLongA


#define VK_CANCEL 0x03
#define IDI_APPLICATION ((unsigned long)32512)
#define WS_VISIBLE 0x10000000UL
#define WS_CHILD 0x40000000UL
#define WS_POPUP 0x80000000UL
#define WS_BORDER 0x00800000UL
#define WS_SYSMENU 0x00080000UL
#define WS_MINIMIZEBOX 0x00020000UL
#define WS_MAXIMIZEBOX 0x00010000UL
#define WS_OVERLAPPED 0
#define WS_CAPTION 0x00C00000UL
#define WS_OVERLAPPEDWINDOW 0x00CF0000UL
#define DDERR_INVALIDCAPS ((long)0x88760028L)
#define D3DFVF_XYZRHW 0x004
#define D3DFVF_XYZ 0x002
#define D3DFVF_NORMAL 0x010
#define D3DFVF_DIFFUSE 0x040
#define D3DFVF_SPECULAR 0x080
#define D3DFVF_TEX1 0x100
#define D3DPOOL_DEFAULT 0
#define D3DPOOL_MANAGED 1
#define D3DPOOL_SYSTEMMEM 2
#define D3DUSAGE_DYNAMIC 0x200
#define D3DLOCK_DISCARD 0x2000
#define D3DLOCK_NOOVERWRITE 0x1000
#ifdef __cplusplus
extern "C" {
#endif
int FlushFileBuffers(unsigned long h);
int GetTimeFormat(unsigned long lcid, unsigned long flags, const void *time, const char *fmt, char *buf, int size);
unsigned long GetStockObject(int obj);
unsigned long ImmGetDefaultIMEWnd(unsigned long h);
#ifdef __cplusplus
}
#endif


#define VK_CLEAR 0x0C
#define GWL_WNDPROC (-4)
#define GWL_STYLE (-16)
#define GWL_EXSTYLE (-20)
#define WS_EX_TOOLWINDOW 0x00000080UL
#define WS_EX_WINDOWEDGE 0x00000100UL
#define WS_EX_CLIENTEDGE 0x00000200UL
#define WS_EX_STATICEDGE 0x00020000UL
#define WM_IME_CONTROL 0x0283
#define DDERR_INVALIDPIXELFORMAT ((long)0x887600E7L)
#define D3DPT_POINTLIST 1
#define D3DPT_LINELIST 2
#define D3DPT_LINESTRIP 3
#define D3DPT_TRIANGLELIST 4
#define D3DPT_TRIANGLESTRIP 5
#define D3DPT_TRIANGLEFAN 6
#ifdef __cplusplus
extern "C" {
#endif
char *PathRemoveFileSpecA(char *path);
unsigned long CreateMutexA(void *attr, int initial, const char *name);
#ifdef __cplusplus
}
static inline unsigned long LoadIconA(unsigned long h, unsigned long id) { return LoadIconA(h, (const char*)(unsigned long)id); }
static inline long long ptweb_filelengthi64(int fd) { struct stat st; return (fstat(fd, &st) == 0) ? (long long)st.st_size : -1; }
#endif
#define PathRemoveFileSpec PathRemoveFileSpecA
#define _filelengthi64(fd) ptweb_filelengthi64(fd)


#define VK_PAUSE 0x13
#define VK_NUMLOCK 0x90
#define VK_SCROLL 0x91
#define WM_ACTIVATEAPP 0x001C
#define WAIT_ABANDONED 0x00000080UL
#define IMC_OPENSTATUSWINDOW 0x0021
#define IMC_CLOSESTATUSWINDOW 0x0022
#define PM_NOREMOVE 0
#define PM_REMOVE 1
#define DDERR_INVALIDOBJECT ((long)0x887600E6L)
#define D3DRS_ZENABLE 7
#define D3DRS_FILLMODE 8
#define D3DRS_SHADEMODE 9
#define D3DRS_ZWRITEENABLE 14
#define D3DRS_ALPHATESTENABLE 15
#define D3DRS_SRCBLEND 19
#define D3DRS_DESTBLEND 20
#define D3DRS_CULLMODE 22
#define D3DRS_ZFUNC 23
#define D3DRS_ALPHAREF 24
#define D3DRS_ALPHAFUNC 25
#define D3DRS_ALPHABLENDENABLE 27
#define D3DRS_FOGENABLE 28
typedef struct _D3DLOCKED_RECT { int Pitch; void *pBits; } D3DLOCKED_RECT;
#ifdef __cplusplus
extern "C" {
#endif
int Shell_NotifyIconA(unsigned long msg, NOTIFYICONDATAA *data);
long SetWindowLongA(unsigned long h, int index, long value);
long GetWindowLongA(unsigned long h, int index);
#ifdef __cplusplus
}
#endif
#define Shell_NotifyIcon Shell_NotifyIconA
#define SetWindowLong SetWindowLongA
#define GetWindowLong GetWindowLongA
#define _lseeki64(fd, off, org) lseek((fd), (off), (org))


#define VK_KANA 0x15
#define VK_KANJI 0x19
#define VK_CONVERT 0x1C
#define VK_NONCONVERT 0x1D
#define DDERR_INVALIDPARAMS ((long)0x887600E5L)
#define DISCL_EXCLUSIVE 0x00000001
#define DISCL_NONEXCLUSIVE 0x00000002
#define DISCL_FOREGROUND 0x00000004
#define DISCL_BACKGROUND 0x00000008
#define D3D_OK ((long)0)
#define D3DBLEND_ZERO 1
#define D3DBLEND_ONE 2
#define D3DBLEND_SRCCOLOR 3
#define D3DBLEND_INVSRCCOLOR 4
#define D3DBLEND_SRCALPHA 5
#define D3DBLEND_INVSRCALPHA 6
#define D3DBLEND_DESTALPHA 7
#define D3DBLEND_INVDESTALPHA 8
#define D3DBLEND_DESTCOLOR 9
#define D3DBLEND_INVDESTCOLOR 10
#ifdef __cplusplus
extern "C" {
#endif
int RegisterHotKey(unsigned long h, int id, unsigned int mods, unsigned int vk);
int UnregisterHotKey(unsigned long h, int id);
unsigned long GetMenu(unsigned long h);
int ReleaseMutex(unsigned long h);
unsigned long ImmSetConversionStatus(void *himc, unsigned long conv, unsigned long sentence);
int PeekMessageA(void *msg, unsigned long h, unsigned int min, unsigned int max, unsigned int remove);
#ifdef __cplusplus
}
#endif
#define PeekMessage PeekMessageA


#define VK_ACCEPT 0x1E
#define SM_CXSCREEN 0
#define SM_CYSCREEN 1
#define ERROR_FILE_NOT_FOUND 2
#define ERROR_PATH_NOT_FOUND 3
#define ERROR_ACCESS_DENIED 5
#define DDERR_LOCKEDSURFACES ((long)0x887602A6L)
#define D3DFILL_POINT 1
#define D3DFILL_WIREFRAME 2
#define D3DFILL_SOLID 3
typedef struct _DIMOUSESTATE { long lX, lY, lZ; unsigned char rgbButtons[4]; } DIMOUSESTATE, *LPDIMOUSESTATE;
typedef struct _DIMOUSESTATE2 { long lX, lY, lZ; unsigned char rgbButtons[8]; } DIMOUSESTATE2, *LPDIMOUSESTATE2;
typedef struct _DIKEYBOARDSTATE { unsigned char dik[256]; } DIKEYBOARDSTATE;
#ifdef __cplusplus
bool PtReleaseOpenVirtual(const char *path, const char *mode, FILE **stream);
bool PtReleaseQuietPath(const char *path);
extern "C" {
#endif
void SetLastError(unsigned long err);
int AdjustWindowRectEx(void *rect, unsigned long style, int menu, unsigned long exStyle);
int GetSystemMetrics(int index);
int TranslateMessage(const void *msg);
#ifdef __cplusplus
}
#endif


#define MOD_ALT 0x0001
#define MOD_CONTROL 0x0002
#define MOD_SHIFT 0x0004
#define MOD_WIN 0x0008
#define VK_MODECHANGE 0x1F
#define SPI_GETWORKAREA 0x0030
#define DDERR_NOALPHAHW ((long)0x88760299L)
#define D3DCULL_NONE 1
#define D3DCULL_CW 2
#define D3DCULL_CCW 3
typedef WIN32_FIND_DATA WIN32_FIND_DATAA, *LPWIN32_FIND_DATAA;
#ifdef __cplusplus
extern "C" {
#endif
int SystemParametersInfoA(unsigned int action, unsigned int param, void *ptr, unsigned int winini);
unsigned long GetKeyboardLayout(unsigned long thread);
int DestroyWindow(unsigned long h);
#ifdef __cplusplus
}
#endif
#define SystemParametersInfo SystemParametersInfoA


#define SW_HIDE 0
#define SW_SHOWNORMAL 1
#define SW_SHOW 5
#define VK_PRIOR 0x21
#define VK_NEXT 0x22
#define VK_END 0x23
#define VK_HOME 0x24
#define VK_INSERT 0x2D
#define VK_DELETE 0x2E
#define WM_SETCURSOR 0x0020
#define SWP_NOSIZE 0x0001
#define SWP_NOMOVE 0x0002
#define SWP_NOZORDER 0x0004
#define SWP_NOACTIVATE 0x0010
#define SWP_SHOWWINDOW 0x0040
#define SWP_HIDEWINDOW 0x0080
#define DDERR_NOCOOPERATIVELEVELSET ((long)0x887600E4L)
#define D3DRS_STENCILENABLE 52
#define D3DRS_STENCILFAIL 53
#define D3DRS_STENCILZFAIL 54
#define D3DRS_STENCILPASS 55
#define D3DRS_STENCILFUNC 56
#define D3DRS_STENCILREF 57
#define D3DRS_STENCILMASK 58
#define D3DRS_STENCILWRITEMASK 59
#define D3DRS_CLIPPLANEENABLE 60
#ifdef __cplusplus
extern "C" {
#endif
unsigned long ImmIsIME(unsigned long hkl);
#ifdef __cplusplus
}
#endif
#define FindFirstFile FindFirstFileA
#define FindNextFile FindNextFileA


#define WM_HOTKEY 0x0312
#define VK_SELECT 0x29
#define VK_PRINT 0x2A
#define VK_EXECUTE 0x2B
#define VK_HELP 0x2F
#define HWND_TOP ((unsigned long)0)
#define HWND_BOTTOM ((unsigned long)1)
#define HWND_TOPMOST ((unsigned long)-1)
#define HWND_NOTOPMOST ((unsigned long)-2)
#define HTNOWHERE 0
#define HTCLIENT 1
#define HTCAPTION 2
#define IME_CHOTKEY_IME_NONIME_TOGGLE 0x10
#define IME_CHOTKEY_SHAPE_TOGGLE 0x11
#define IME_CHOTKEY_SYMBOL_TOGGLE 0x12
#define DDERR_NODIRECTDRAWHW ((long)0x88760298L)
#define D3DRS_CLIPPING 26


#define VK_SEPARATOR 0x6C
#define WM_INPUTLANGCHANGEREQUEST 0x0050
#define DDERR_NOEMULATION ((long)0x887600E3L)
#define D3DRS_VERTEXBLEND 207
typedef struct _MEMORYSTATUS { unsigned long dwLength, dwMemoryLoad, dwTotalPhys, dwAvailPhys, dwTotalPageFile, dwAvailPageFile, dwTotalVirtual, dwAvailVirtual; } MEMORYSTATUS, *LPMEMORYSTATUS;
#ifdef __cplusplus
extern "C" {
#endif
int IsWindow(unsigned long h);
int SetWindowPos(unsigned long h, unsigned long after, int x, int y, int cx, int cy, unsigned int flags);
unsigned long ImmSimulateHotKey(unsigned long h, unsigned long hotkey);
void GlobalMemoryStatus(MEMORYSTATUS *st);
#ifdef __cplusplus
}
#endif


#define VK_F1 0x70
#define VK_F2 0x71
#define VK_F3 0x72
#define VK_F4 0x73
#define VK_F5 0x74
#define VK_F6 0x75
#define VK_F7 0x76
#define VK_F8 0x77
#define VK_F9 0x78
#define VK_F10 0x79
#define VK_F11 0x7A
#define VK_F12 0x7B
#define WM_IME_SETCONTEXT 0x0281
#define WM_IME_NOTIFY 0x0282
#define WM_IME_STARTCOMPOSITION 0x010D
#define WM_IME_ENDCOMPOSITION 0x010E
#define WM_IME_COMPOSITION 0x010F
#define DDERR_NOEXCLUSIVEMODE ((long)0x887600E2L)
#define DDERR_WRONGMODE ((long)0x887600E1L)
#define DDERR_NOFLIPHW ((long)0x887600E0L)
#define DDERR_NOMIPMAPHW ((long)0x887600DFL)
#define DDERR_NOOVERLAYHW ((long)0x887600DEL)
#define DDERR_NOZBUFFERHW ((long)0x887600DDL)
#define DDERR_OUTOFMEMORY ((long)0x8007000EL)
#define DDERR_OUTOFVIDEOMEMORY ((long)0x8876017EL)
#define DDERR_PRIMARYSURFACEALREADYEXISTS ((long)0x887600DDL)
#define DDERR_SURFACEBUSY ((long)0x887601EAL)
#define D3DRS_INDEXEDVERTEXBLENDENABLE 208
#ifdef __cplusplus
extern "C" {
#endif
unsigned int timeBeginPeriod(unsigned int res);
unsigned int timeEndPeriod(unsigned int res);
unsigned long ImmGetConversionStatus(void *himc, unsigned long *conv, unsigned long *sentence);
#ifdef __cplusplus
}
#endif


#define MAKELONG(a, b) ((long)(((unsigned short)(a)) | ((unsigned long)((unsigned short)(b))) << 16))
#define MAKEWPARAM(l, h) ((unsigned int)MAKELONG((l), (h)))
#define MAKELPARAM(l, h) ((long)MAKELONG((l), (h)))
#define VK_F13 0x7C
#define VK_F14 0x7D
#define VK_F15 0x7E
#define VK_F16 0x7F
#define VK_F17 0x80
#define VK_F18 0x81
#define VK_F19 0x82
#define VK_F20 0x83
#define VK_F21 0x84
#define VK_F22 0x85
#define VK_F23 0x86
#define VK_F24 0x87
#define WM_SYSCOMMAND 0x0112
#define IME_CMODE_NATIVE 0x0001
#define IME_CMODE_KATAKANA 0x0002
#define IME_CMODE_LANGUAGE 0x0003
#define IME_CMODE_FULLSHAPE 0x0008
#define IME_CMODE_ROMAN 0x0010
#define IME_CMODE_CHARCODE 0x0020
#define IME_CMODE_HANJACONVERT 0x0040
#define IME_CMODE_SOFTKB 0x0080
#define IME_CMODE_NOCONVERSION 0x0100
#define IME_CMODE_EUDC 0x0200
#define IME_CMODE_SYMBOL 0x0400
#define IME_CMODE_FIXED 0x0800
#define DSERR_ALLOCATED ((long)0x8878000AL)
#define DSERR_CONTROLUNAVAIL ((long)0x8878001EL)
#define DSERR_INVALIDPARAM ((long)0x80070057L)
#define DSERR_INVALIDCALL ((long)0x88780032L)
#define DSERR_GENERIC ((long)0x80004005L)
#define DSERR_PRIOLEVELNEEDED ((long)0x88780046L)
#define DSERR_OUTOFMEMORY ((long)0x8007000EL)
#define DSERR_BADFORMAT ((long)0x88780064L)
#define DSERR_UNSUPPORTED ((long)0x80004001L)
#define DSERR_NODRIVER ((long)0x88780078L)
#define DSERR_BUFFERLOST ((long)0x88780096L)
#define DSERR_ALREADYINITIALIZED ((long)0x887800AAL)
#define DSERR_NOAGGREGATION ((long)0x80040110L)
#define DSERR_BUFFERTOOSMALL ((long)0x887800C8L)
#define DSERR_OTHERAPPHASPRIO ((long)0x8878012CL)
#define DSERR_UNINITIALIZED ((long)0x88780137L)
#define DSERR_NOCAPTURE ((long)0x88780155L)
#define DSERR_BADSTREAMID ((long)0x88780169L)
#define DSERR_ALREADYCAPTURED ((long)0x88780191L)
#define DSERR_NOTCAPTURED ((long)0x887801A5L)
#define D3DTSS_COLOROP 1
#define D3DTSS_COLORARG1 2
#define D3DTSS_COLORARG2 3
#define D3DTSS_ALPHAOP 4
#define D3DTSS_ALPHAARG1 5
#define D3DTSS_ALPHAARG2 6
#define D3DTSS_BUMPENVMAT00 7
#define D3DTSS_BUMPENVMAT01 8
#define D3DTSS_BUMPENVMAT10 9
#define D3DTSS_BUMPENVMAT11 10
#define D3DTSS_TEXCOORDINDEX 11
#define D3DTSS_TEXTURETRANSFORMFLAGS 24
#define D3DTSS_COLORARG0 26
#define D3DTSS_ALPHAARG0 27
#define D3DTSS_RESULTARG 28
#define D3DTOP_DISABLE 1
#define D3DTOP_SELECTARG1 2
#define D3DTOP_SELECTARG2 3
#define D3DTOP_MODULATE 4
#define D3DTOP_MODULATE2X 5
#define D3DTOP_MODULATE4X 6
#define D3DTOP_ADD 7
#define D3DTOP_ADDSIGNED 8
#define D3DTOP_SUBTRACT 10
#define D3DTA_SELECTMASK 0x0000000f
#define D3DTA_DIFFUSE 0x00000000
#define D3DTA_CURRENT 0x00000001
#define D3DTA_TEXTURE 0x00000002
#define D3DTA_SPECULAR 0x00000004
#define D3DTA_TEMP 0x00000005
#define D3DTA_ALPHAREPLICATE 0x00000020
#define D3DTA_COMPLEMENT 0x00000010


#define VK_CAPITAL 0x14
#define DSERR_NOINTERFACE ((long)0x80004002L)
#define IME_SMODE_NONE 0x0000
#define IME_SMODE_PLAURALCLAUSE 0x0001
#define IME_SMODE_SINGLECONVERT 0x0002
#define IME_SMODE_AUTOMATIC 0x0004
#define IME_SMODE_PHRASEPREDICT 0x0008
#define IME_SMODE_CONVERSATION 0x0010
#define SC_SIZE 0xF000
#define SC_MOVE 0xF010
#define SC_MINIMIZE 0xF020
#define SC_MAXIMIZE 0xF030
#define SC_CLOSE 0xF060
#define SC_KEYMENU 0xF100
#define SC_RESTORE 0xF120
#define TH32CS_SNAPPROCESS 0x00000002
#define D3DSAMP_ADDRESSU 1
#define D3DSAMP_ADDRESSV 2
#define D3DSAMP_ADDRESSW 3
#define D3DSAMP_BORDERCOLOR 4
#define D3DSAMP_MAGFILTER 5
#define D3DSAMP_MINFILTER 6
#define D3DSAMP_MIPFILTER 7
#define D3DTEXF_NONE 0
#define D3DTEXF_POINT 1
#define D3DTEXF_LINEAR 2
#define D3DTEXF_ANISOTROPIC 3
#define D3DTADDRESS_WRAP 1
#define D3DTADDRESS_MIRROR 2
#define D3DTADDRESS_CLAMP 3
typedef struct _PROCESSENTRY32 { unsigned long dwSize, cntUsage, th32ProcessID, th32DefaultHeapID, th32ModuleID, cntThreads, th32ParentProcessID; long pcPriClassBase; unsigned long dwFlags; char szExeFile[260]; } PROCESSENTRY32, *PPROCESSENTRY32;
#ifdef __cplusplus
extern "C" {
#endif
unsigned long CreateToolhelp32Snapshot(unsigned long flags, unsigned long pid);
int Process32First(unsigned long h, PROCESSENTRY32 *pe);
int Process32Next(unsigned long h, PROCESSENTRY32 *pe);
#ifdef __cplusplus
}
#endif


#define TEXT(x) x
#define WM_KEYFIRST 0x0100
#define WM_KEYLAST 0x0109
#define D3DTTFF_DISABLE 0
#define D3DTTFF_COUNT1 1
#define D3DTTFF_COUNT2 2
#define D3DTTFF_COUNT3 3
#define D3DTTFF_COUNT4 4
#define D3DTTFF_PROJECTED 256
#define CFS_DEFAULT 0x0000
#define CFS_RECT 0x0001
#define CFS_POINT 0x0002
#define CFS_SCREEN 0x0004
#define CFS_FORCE_POSITION 0x0020
#define CFS_CANDIDATEPOS 0x0040
#define CFS_EXCLUDE 0x0080
typedef struct _COMPOSITIONFORM { unsigned long dwStyle; struct { long x, y; } ptCurrentPos; struct { long left, top, right, bottom; } rcArea; } COMPOSITIONFORM, *LPCOMPOSITIONFORM;
typedef struct _CANDIDATEFORM { unsigned long dwIndex, dwStyle; struct { long x, y; } ptCurrentPos; struct { long left, top, right, bottom; } rcArea; } CANDIDATEFORM, *LPCANDIDATEFORM;
#define DIERR_ACQUIRED ((long)0x80041000L)
#define DIERR_ALREADYINITIALIZED ((long)0x80041010L)
#define DIERR_BADDRIVERVER ((long)0x80041020L)
#define DIERR_BETADIRECTINPUTVERSION ((long)0x80041030L)
#define DIERR_DEVICEFULL ((long)0x80041040L)
#define DIERR_DEVICENOTREG ((long)0x80041050L)
#define DIERR_EFFECTPLAYING ((long)0x80041060L)
#define DIERR_GENERIC ((long)0x80041070L)
#define DIERR_HANDLEEXISTS ((long)0x80041080L)
#define DIERR_HASEFFECTS ((long)0x80041090L)
#define DIERR_INCOMPLETEEFFECT ((long)0x800410A0L)
#define DIERR_INPUTLOST ((long)0x800410B0L)
#define DIERR_INVALIDPARAM ((long)0x800410C0L)
#define DIERR_MOREDATA ((long)0x800410D0L)
#define DIERR_NOAGGREGATION ((long)0x800410E0L)
#define DIERR_NOINTERFACE ((long)0x800410F0L)
#define DIERR_NOTACQUIRED ((long)0x80041100L)
#define DIERR_NOTBUFFERED ((long)0x80041110L)
#define DIERR_NOTDOWNLOADED ((long)0x80041120L)
#define DIERR_NOTEXCLUSIVEACQUIRED ((long)0x80041130L)
#define DIERR_NOTFOUND ((long)0x80041140L)
#define DIERR_NOTINITIALIZED ((long)0x80041150L)
#define DIERR_OLDDIRECTINPUTVERSION ((long)0x80041160L)
#define DIERR_OUTOFMEMORY ((long)0x80041170L)
#define DIERR_UNSUPPORTED ((long)0x80041180L)
#define DIERR_READONLY ((long)0x80041190L)
#define DIERR_REPORTFULL ((long)0x800411A0L)
#define DIERR_UNPLUGGED ((long)0x800411B0L)
#define DIERR_MAPFILEFAIL ((long)0x800411C0L)
#define DIERR_OTHERS ((long)0x800411D0L)


#define PROCESS_ALL_ACCESS 0x001F0FFFUL
#define IMN_SETOPENSTATUS 0x0008
#define IMN_SETCONVERSIONMODE 0x0006
#define IMN_SETSENTENCEMODE 0x0007
#define IMN_OPENCANDIDATE 0x0005
#define IMN_CHANGECANDIDATE 0x0003
#define IMN_CLOSECANDIDATE 0x0004
#ifdef __cplusplus
extern "C" {
#endif
int TerminateProcess(unsigned long h, unsigned int code);
unsigned long OpenProcess(unsigned long access, int inherit, unsigned long pid);
unsigned long ImmSetCompositionWindow(void *himc, COMPOSITIONFORM *form);
unsigned long ImmSetCandidateWindow(void *himc, CANDIDATEFORM *form);
#ifdef __cplusplus
}
#endif

#ifdef __cplusplus
extern "C" {
#endif
static __inline__ char *ptweb_itoa_impl(int value, char *str, int base) {
    char tmp[32]; int i = 0, j = 0, neg = 0;
    if (value == 0) { str[0] = '0'; str[1] = 0; return str; }
    if (value < 0 && base == 10) { neg = 1; value = -value; }
    while (value) { int d = value % base; tmp[i++] = (char)(d < 10 ? '0' + d : 'a' + d - 10); value /= base; }
    if (neg) str[j++] = '-';
    while (i) str[j++] = tmp[--i];
    str[j] = 0; return str;
}
#define itoa ptweb_itoa_impl
#define _itoa ptweb_itoa_impl
#ifdef __cplusplus
}
#endif
