// Minimal objbase.h stub for tests ONLY: GUID, COM macros, IUnknown.
#ifndef PT_TEST_STUB_OBJBASE_H
#define PT_TEST_STUB_OBJBASE_H
#include "windows.h"

struct GUID
{
	unsigned long Data1;
	unsigned short Data2;
	unsigned short Data3;
	unsigned char Data4[8];
};
inline bool operator==(const GUID& a, const GUID& b)
{
	return memcmp(&a, &b, sizeof(GUID)) == 0;
}
inline bool operator!=(const GUID& a, const GUID& b) { return !(a == b); }

typedef GUID IID;
typedef const IID& REFIID;

#define DEFINE_GUID(name, l, w1, w2, b1, b2, b3, b4, b5, b6, b7, b8) \
	static const GUID name = { l, w1, w2, { b1, b2, b3, b4, b5, b6, b7, b8 } }

#define S_OK ((HRESULT)0L)
#define E_FAIL ((HRESULT)0x80004005L)
#define E_NOINTERFACE ((HRESULT)0x80004002L)
#define E_OUTOFMEMORY ((HRESULT)0x8007000EL)
#define SUCCEEDED(hr) (((HRESULT)(hr)) >= 0)
#define FAILED(hr) (((HRESULT)(hr)) < 0)

#define PURE = 0
#define DECLARE_INTERFACE_(iface, base) struct iface : public base
#define STDMETHOD(method) virtual HRESULT method
#define STDMETHOD_(type, method) virtual type method
#define STDMETHODIMP HRESULT
#define STDMETHODIMP_(type) type
#define STDAPI extern "C" HRESULT

static const GUID IID_IUnknown = { 0, 0, 0, { 0, 0, 0, 0, 0, 0, 0, 0 } };

struct IUnknown
{
	virtual HRESULT QueryInterface(REFIID riid, void** ppv) = 0;
	virtual ULONG AddRef() = 0;
	virtual ULONG Release() = 0;
protected:
	virtual ~IUnknown() {}
};

#endif
