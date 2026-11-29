/* PtWeb final-build: definitions for the Win32 stub surface declared in
   ptweb_compat.h / KWin32.h (Emscripten section). Everything is a harmless
   no-op / in-memory fake: the web build draws through ptw_js_present and
   talks through PtWebRelayClient, so the Win32 window/GDI/IME/process APIs
   are never on a live path. Compiled only for the web link. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <time.h>
#include <unistd.h>
#include <sys/stat.h>
#include <emscripten.h>

/* ---- C++ runtime pieces some TUs reference with the project's own
   size_t (unsigned long) mangling ---- */
void *operator new(unsigned long n) { return malloc(n ? n : 1); }
void *operator new[](unsigned long n) { return malloc(n ? n : 1); }
void operator delete(void *p) { free(p); }
void operator delete[](void *p) { free(p); }
extern "C" int __cxa_guard_acquire(unsigned long long *guard) {
    unsigned char *b = (unsigned char *)guard;
    if (*b) return 0;
    *b = 1;
    return 1;
}
extern "C" void __cxa_guard_release(unsigned long long *guard) {
    unsigned char *b = (unsigned char *)guard;
    b[1] = 1;
}
extern "C" void __cxa_guard_abort(unsigned long long *guard) {
    unsigned char *b = (unsigned char *)guard;
    *b = 0;
}

class IServer;
IServer *g_pServer = 0;

extern "C" {

unsigned long GetTickCount(void) { return (unsigned long)emscripten_get_now(); }
unsigned long timeGetTime(void) { return (unsigned long)emscripten_get_now(); }
unsigned int timeBeginPeriod(unsigned int) { return 0; }
unsigned int timeEndPeriod(unsigned int) { return 0; }
unsigned int timeKillEvent(unsigned int) { return 0; }
unsigned int timeSetEvent(unsigned int, unsigned int, void *, unsigned long, unsigned int) { return 0; }
int MulDiv(int a, int b, int c) { return c ? (int)(((long long)a * b) / c) : 0; }
char *lstrcpyn(char *dst, const char *src, int n) {
    if (!dst || n <= 0) return dst;
    if (!src) src = "";
    strncpy(dst, src, (size_t)n - 1);
    dst[n - 1] = 0;
    return dst;
}
char *lstrcpynA(char *dst, const char *src, int n) { return lstrcpyn(dst, src, n); }
unsigned long GetProcAddress(unsigned long, const char *) { return 0; }
unsigned long LoadLibraryA(const char *) { return 0; }
int FreeLibrary(unsigned long) { return 1; }
void Sleep(unsigned long ms) { (void)ms; }
unsigned long GetCurrentProcessId(void) { return 1; }
unsigned long GetCurrentThreadId(void) { return 1; }
void GetLocalTime(void *st) {
    /* SYSTEMTIME layout: 8 WORDs */
    unsigned short *w = (unsigned short *)st;
    time_t t = time(0);
    struct tm tmv;
    localtime_r(&t, &tmv);
    w[0] = (unsigned short)(tmv.tm_year + 1900);
    w[1] = (unsigned short)(tmv.tm_mon + 1);
    w[2] = (unsigned short)tmv.tm_wday;
    w[3] = (unsigned short)tmv.tm_mday;
    w[4] = (unsigned short)tmv.tm_hour;
    w[5] = (unsigned short)tmv.tm_min;
    w[6] = (unsigned short)tmv.tm_sec;
    w[7] = 0;
}
int SystemTimeToTzSpecificLocalTime(void *, const void *in, void *out) {
    if (in != out) memcpy(out, in, 16);
    return 1;
}
unsigned long GetLastError(void) { return 0; }
void SetLastError(unsigned long) {}
long InterlockedExchange(long *target, long value) {
    long old = *target;
    *target = value;
    return old;
}
long InterlockedIncrement(long *p) { return ++(*p); }
long InterlockedDecrement(long *p) { return --(*p); }
long InterlockedCompareExchange(long *target, long exch, long comp) {
    long old = *target;
    if (old == comp) *target = exch;
    return old;
}
void *InterlockedCompareExchangePointer(void **target, void *exch, void *comp) {
    void *old = *target;
    if (old == comp) *target = exch;
    return old;
}
unsigned long CreateEvent(void *, int, int, const char *) { static unsigned long s_ev = 0xE001; return ++s_ev; }
int SetEvent(unsigned long) { return 1; }
int ResetEvent(unsigned long) { return 1; }
unsigned long CreateMutexA(void *, int, const char *) { static unsigned long s_mu = 0xE101; return ++s_mu; }
int ReleaseMutex(unsigned long) { return 1; }
unsigned long WaitForSingleObject(unsigned long, unsigned long) { return 0; }
unsigned long WaitForMultipleObjects(unsigned long n, const unsigned long *, int, unsigned long) { (void)n; return 0; }
int CloseHandle(unsigned long) { return 1; }
unsigned long CreateThread(void *, unsigned long, void *, void *, unsigned long, unsigned long *) { return 0; }
int GetExitCodeThread(unsigned long, unsigned long *code) { if (code) *code = 0; return 1; }
int TerminateProcess(unsigned long, unsigned int) { return 1; }
unsigned long OpenProcess(unsigned long, int, unsigned long) { return 0; }
unsigned long CreateToolhelp32Snapshot(unsigned long, unsigned long) { return 0; }
int Process32First(unsigned long, void *) { return 0; }
int Process32Next(unsigned long, void *) { return 0; }

/* ---- files / profile ---- */
static void ptweb_normpath(const char *in, char *out, unsigned long cap) {
    unsigned long i = 0;
    if (!in) { if (cap) out[0] = 0; return; }
    for (; in[i] && i + 1 < cap; i++) out[i] = (in[i] == '\\') ? '/' : in[i];
    out[i] = 0;
}
unsigned long GetFileAttributesA(const char *path) {
    char norm[1024];
    struct stat st;
    ptweb_normpath(path, norm, sizeof(norm));
    if (stat(norm, &st) != 0) return 0xFFFFFFFFUL;
    return S_ISDIR(st.st_mode) ? 0x10UL : 0x80UL;
}
int GetFileAttributesExA(const char *path, int, void *data) {
    char norm[1024];
    struct stat st;
    ptweb_normpath(path, norm, sizeof(norm));
    if (stat(norm, &st) != 0) return 0;
    if (data) {
        unsigned long *dw = (unsigned long *)data;
        dw[0] = S_ISDIR(st.st_mode) ? 0x10UL : 0x80UL;
        dw[9] = (unsigned long)((unsigned long long)st.st_size >> 32);
        dw[10] = (unsigned long)(st.st_size & 0xFFFFFFFFULL);
    }
    return 1;
}
unsigned long GetModuleFileNameA(unsigned long, char *buf, unsigned long size) {
    if (buf && size) { strncpy(buf, "client.wasm", size - 1); buf[size - 1] = 0; return 9; }
    return 0;
}
unsigned long GetCurrentDirectoryA(unsigned long size, char *buf) {
    if (buf && size) { strncpy(buf, "/", size - 1); buf[size - 1] = 0; return 1; }
    return 1;
}
int SetCurrentDirectoryA(const char *) { return 1; }
int CreateDirectoryA(const char *, void *) { return 1; }
int RemoveDirectoryA(const char *) { return 1; }
int DeleteFileA(const char *path) { return unlink(path) == 0; }
int CopyFileA(const char *, const char *, int) { return 0; }
int MoveFileExA(const char *, const char *, unsigned long) { return 0; }
int SetFileAttributesA(const char *, unsigned long) { return 1; }
unsigned long GetFullPathNameA(const char *path, unsigned long size, char *buf, char **) {
    if (buf && size) { strncpy(buf, path ? path : "", size - 1); buf[size - 1] = 0; }
    return (unsigned long)strlen(buf ? buf : "");
}
unsigned long GetTempPathA(unsigned long size, char *buf) {
    if (buf && size) { strncpy(buf, "/tmp/", size - 1); buf[size - 1] = 0; return 5; }
    return 5;
}
unsigned int GetTempFileNameA(const char *, const char *, unsigned int, char *buf) {
    if (buf) strcpy(buf, "/tmp/ptweb.tmp");
    return 1;
}
unsigned long GetFileSize(unsigned long, unsigned long *high) { if (high) *high = 0; return 0; }
int GetFileTime(unsigned long, void *, void *, void *) { return 0; }
int CompareFileTime(const void *a, const void *b) { return memcmp(a, b, 8); }
int FileTimeToLocalFileTime(const void *in, void *out) { if (in != out) memcpy(out, in, 8); return 1; }
int FileTimeToSystemTime(const void *ft, void *st) { (void)ft; GetLocalTime(st); return 1; }
int FlushFileBuffers(unsigned long) { return 1; }
int WriteFile(unsigned long, const void *, unsigned long n, unsigned long *written, void *) {
    if (written) *written = n;
    return 1;
}
int ReadFile(unsigned long, void *, unsigned long, unsigned long *read, void *) {
    if (read) *read = 0;
    return 1;
}
unsigned long FindFirstFileA(const char *, void *) { return 0xFFFFFFFFUL; }
int FindNextFileA(unsigned long, void *) { return 0; }
int FindClose(unsigned long) { return 1; }
unsigned int GetPrivateProfileIntA(const char *, const char *, int def, const char *) { return (unsigned int)def; }
unsigned long GetPrivateProfileStringA(const char *, const char *, const char *def, char *buf, unsigned long size, const char *) {
    if (buf && size) { strncpy(buf, def ? def : "", size - 1); buf[size - 1] = 0; return (unsigned long)strlen(buf); }
    return 0;
}
int GetOpenFileName(void *) { return 0; }
int GetSaveFileName(void *) { return 0; }
unsigned long GetEnvironmentVariableA(const char *, char *buf, unsigned long size) {
    if (buf && size) { buf[0] = 0; }
    return 0;
}
int GetComputerName(char *buf, unsigned long *size) {
    if (buf && size && *size > 8) { strcpy(buf, "ptweb"); *size = 5; return 1; }
    return 0;
}
unsigned long GetVersion(void) { return 0x0005; }
unsigned long GetSystemDirectoryA(char *buf, unsigned long size) {
    if (buf && size) { strncpy(buf, "/", size - 1); buf[size - 1] = 0; return 1; }
    return 1;
}
int SHGetSpecialFolderPath(unsigned long, char *path, int, int) {
    if (path) strcpy(path, "/");
    return 1;
}
char *PathFindFileNameA(const char *path) {
    const char *s = path ? strrchr(path, '/') : 0;
    const char *b = path ? strrchr(path, '\\') : 0;
    const char *p = s > b ? s : b;
    return (char *)(p ? p + 1 : (path ? path : ""));
}
int PathRemoveExtensionA(char *path) {
    char *d = path ? strrchr(path, '.') : 0;
    char *s = path ? strrchr(path, '/') : 0;
    if (d && d > s) *d = 0;
    return 1;
}
char *PathRemoveFileSpecA(char *path) {
    char *s = path ? strrchr(path, '/') : 0;
    char *b = path ? strrchr(path, '\\') : 0;
    char *p = s > b ? s : b;
    if (p) *p = 0;
    return path;
}
int GetDateFormat(unsigned long, unsigned long, const void *, const char *, char *buf, int size) {
    if (buf && size) { strncpy(buf, "2026-11-29", size - 1); buf[size - 1] = 0; return 11; }
    return 11;
}
int GetTimeFormat(unsigned long, unsigned long, const void *, const char *, char *buf, int size) {
    if (buf && size) { strncpy(buf, "00:00:00", size - 1); buf[size - 1] = 0; return 9; }
    return 9;
}

/* ---- window / GDI / input ---- */
unsigned long GetDC(unsigned long) { return 0; }
int ReleaseDC(unsigned long, unsigned long) { return 1; }
unsigned long SetFocus(unsigned long h) { return h; }
int ShowWindow(unsigned long, int) { return 1; }
int UpdateWindow(unsigned long) { return 1; }
int DestroyWindow(unsigned long) { return 1; }
int IsWindow(unsigned long) { return 0; }
int InvalidateRect(unsigned long, const void *, int) { return 1; }
void PostQuitMessage(int) {}
int ShowCursor(int) { return 0; }
unsigned long SetCursor(unsigned long h) { return h; }
int SetCursorPos(int, int) { return 1; }
int GetCursorPos(void *pt) { if (pt) { ((long *)pt)[0] = 0; ((long *)pt)[1] = 0; } return 1; }
int ScreenToClient(unsigned long, void *) { return 1; }
int ClientToScreen(unsigned long, void *) { return 1; }
int SetForegroundWindow(unsigned long) { return 1; }
unsigned long LoadCursorA(unsigned long, const char *) { return 0; }
unsigned long LoadIconA(unsigned long, const char *) { return 0; }
unsigned long LoadCursorFromFileA(const char *) { return 0; }
unsigned long GetStockObject(int) { return 0; }
unsigned short RegisterClassA(const void *) { return 1; }
unsigned long CreateWindowExA(unsigned long, const char *, const char *, unsigned long, int, int, int, int, unsigned long, unsigned long, unsigned long, void *) { return 0; }
long DefWindowProcA(unsigned long, unsigned int, unsigned int, long) { return 0; }
long CallWindowProcA(void *proc, unsigned long h, unsigned int m, unsigned int w, long l) {
    (void)proc; (void)h; (void)m; (void)w; (void)l; return 0;
}
unsigned long SendMessageA(unsigned long, unsigned int, unsigned long, long) { return 0; }
int PostMessageA(unsigned long, unsigned int, unsigned long, long) { return 1; }
int GetMessage(void *, unsigned long, unsigned int, unsigned int) { return 0; }
int PeekMessageA(void *, unsigned long, unsigned int, unsigned int, unsigned int) { return 0; }
int TranslateMessage(const void *) { return 0; }
long DispatchMessageA(const void *) { return 0; }
int WaitMessage(void) { return 1; }
long SetWindowLongA(unsigned long, int, long) { return 0; }
long GetWindowLongA(unsigned long, int) { return 0; }
int SetWindowPos(unsigned long, unsigned long, int, int, int, int, unsigned int) { return 1; }
int AdjustWindowRectEx(void *, unsigned long, int, unsigned long) { return 1; }
unsigned long GetMenu(unsigned long) { return 0; }
int GetSystemMetrics(int index) { return index == 1 ? 768 : 1024; }
int SystemParametersInfoA(unsigned int, unsigned int, void *ptr, unsigned int) {
    if (ptr) { ((long *)ptr)[0] = 0; ((long *)ptr)[1] = 0; ((long *)ptr)[2] = 1024; ((long *)ptr)[3] = 768; }
    return 1;
}
unsigned long GetClassLongA(unsigned long, int) { return 0; }
int RegisterHotKey(unsigned long, int, unsigned int, unsigned int) { return 1; }
int UnregisterHotKey(unsigned long, int) { return 1; }
int Shell_NotifyIconA(unsigned long, void *) { return 1; }
void *GlobalAlloc(unsigned int, unsigned long size) { return malloc(size ? size : 1); }
void *GlobalLock(void *h) { return h; }
int GlobalUnlock(void *) { return 0; }
void *GlobalFree(void *h) { free(h); return 0; }
int OpenClipboard(unsigned long) { return 1; }
int CloseClipboard(void) { return 1; }
int EmptyClipboard(void) { return 1; }
unsigned long GetClipboardData(unsigned int) { return 0; }
unsigned long SetClipboardData(unsigned int, unsigned long h) { return h; }
unsigned long ShellExecuteA(unsigned long, const char *, const char *, const char *, const char *, int) { return 0; }
int MessageBoxA(unsigned long, const char *text, const char *, unsigned int) {
    fprintf(stderr, "[ptweb] MessageBox: %s\n", text ? text : "");
    return 1;
}
short GetKeyState(int) { return 0; }
short GetAsyncKeyState(int) { return 0; }
unsigned long GetKeyboardLayout(unsigned long) { return 0; }
int mciSendStringA(const char *, char *, unsigned int, unsigned long) { return 0; }

/* ---- IME ---- */
void *ImmGetContext(unsigned long) { return 0; }
unsigned long ImmReleaseContext(unsigned long, void *) { return 0; }
unsigned long ImmGetOpenStatus(void *) { return 0; }
unsigned long ImmSetOpenStatus(void *, unsigned long) { return 0; }
unsigned long ImmIsIME(unsigned long) { return 0; }
unsigned long ImmGetDefaultIMEWnd(unsigned long) { return 0; }
unsigned long ImmSimulateHotKey(unsigned long, unsigned long) { return 0; }
unsigned long ImmSetConversionStatus(void *, unsigned long, unsigned long) { return 0; }
unsigned long ImmGetConversionStatus(void *, unsigned long *conv, unsigned long *sent) {
    if (conv) *conv = 0;
    if (sent) *sent = 0;
    return 0;
}
unsigned long ImmSetCompositionWindow(void *, void *) { return 0; }
unsigned long ImmSetCandidateWindow(void *, void *) { return 0; }

struct in_addr { unsigned long s_addr; };
/* ---- winsock leftovers used by a few client TUs ---- */
int WSAStartup(unsigned short, void *) { return 0; }
int WSACleanup(void) { return 0; }
void *gethostbyname(const char *) { return 0; }
char *inet_ntoa(struct in_addr in) { (void)in; return (char *)"0.0.0.0"; }
unsigned long inet_addr(const char *) { return 0; }

} /* extern "C" */
extern "C" unsigned long FindWindowA(const char *, const char *) { return 0; }
extern "C" int IsBadReadPtr(const void *, unsigned int) { return 0; }
extern "C" void lua_outerrmsg(const char *msg) { fprintf(stderr, "%s", msg ? msg : ""); }
extern "C" void lua_outoutmsg(const char *msg) { fprintf(stdout, "%s", msg ? msg : ""); }
extern "C" int jpeg_decode_init(int, int) { return 0; }
extern "C" int jpeg_decode_info(unsigned char *, void *) { return 0; }
extern "C" int jpeg_decode_data(unsigned short *, void *) { return 0; }
extern "C" int jpeg_decode_dataEx(unsigned short *, int, void *) { return 0; }
extern "C" int mp3_decode_head(unsigned char *, void *) { return 0; }
extern "C" int mp3_decode_init(void *, int, int, int, int) { return 0; }
extern "C" void mp3_decode_info(void *) {}
extern "C" int mp3_decode_frame(unsigned char *, unsigned char *) { return 0; }
extern "C" unsigned long CreateFileA(const char *, unsigned long, unsigned long, void *, unsigned long, unsigned long, unsigned long) { return 0xFFFFFFFFUL; }
extern "C" int SetCaretPos(int, int) { return 1; }
extern "C" void GlobalMemoryStatus(void *st) {
    unsigned long *dw = (unsigned long *)st;
    if (dw) { dw[0] = 32; dw[1] = 10; dw[2] = 512UL << 20; dw[3] = 256UL << 20; dw[4] = 1024UL << 20; dw[5] = 512UL << 20; dw[6] = 1024UL << 20; dw[7] = 512UL << 20; }
}
/* CreateTextFilter: provided by the real FilterText.cpp in this build. */
