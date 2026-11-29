// Minimal windows.h stub for syntax/behaviour tests ONLY (not for a real
// build -- step 4 owns the real KWin32 stub). Just enough for the real
// IClient.h / RainbowInterface.h / Cipher.h to compile under g++.
#ifndef PT_TEST_STUB_WINDOWS_H
#define PT_TEST_STUB_WINDOWS_H
#ifndef _WINDOWS_
#define _WINDOWS_
#endif
#include <stddef.h>
#include <string.h>

typedef void VOID;
typedef void* LPVOID;
typedef void* HANDLE;
typedef unsigned char BYTE;
typedef unsigned short WORD;
typedef unsigned long DWORD;
typedef unsigned long ULONG;
typedef long LONG;
typedef int BOOL;
typedef long HRESULT;
#define CALLBACK
#define WINAPI
#define TRUE 1
#define FALSE 0

#endif
