//---------------------------------------------------------------------------
// PtWebRelayClient.cpp -- see PtWebRelayClient.h for design and contract.
// Only compiled in the __EMSCRIPTEN__ branch.
//---------------------------------------------------------------------------
#if defined(__EMSCRIPTEN__)

#include "PtWebRelayClient.h"
#include "Cipher.h"				// ACCOUNT_BEGIN, CIPHER_PROTOCOL_TYPE (MultiServer/Common)
#include "KSG_EncodeDecode.h"	// KSG_EncodeBuf / KSG_DecodeBuf (MultiServer/Common)

#include <emscripten/emscripten.h>	// emscripten_get_now
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

// The Win32 original gives WaitAndVerifyCipher a 1000 s select timeout
// (SocketClient.cpp g_dwTimeout). On web there is no blocking wait; the
// deadline is checked opportunistically from GetPackFromServer /
// SendPackToServer, which NetConnectAgent::Breathe calls every frame.
// 30 s is a deliberate, documented tightening for an interactive login.
static const double PT_WEB_CONNECT_TIMEOUT_MS = 30000.0;

// sizeof(WORD) + sizeof(ACCOUNT_BEGIN) with #pragma pack(1): 2 + 32 = 34.
static const size_t PT_CIPHER_HEADER_SIZE = sizeof(WORD) + sizeof(ACCOUNT_BEGIN);

CPtWebRelayClient::CPtWebRelayClient(size_t bufferSize)
	: m_lRefCount(0)
	, m_bufferSize(bufferSize > 0 ? bufferSize : 8192)
	, m_lpCallBackParam(NULL)
	, m_pfnCallbackClientEvent(NULL)
	, m_socket(0)
	, m_state(stateIdle)
	, m_wsOpen(false)
	, m_closeFired(false)
	, m_connectStartMs(0)
	, m_uServerKey(0)
	, m_uClientKey(0)
	, m_pStream(NULL)
	, m_streamUsed(0)
	, m_streamCap(0)
	, m_pReadPacket(NULL)
	, m_readPacketUsed(0)
	, m_pSendHead(NULL)
	, m_pSendTail(NULL)
{
	m_pStream = (unsigned char*)malloc(m_bufferSize + PT_CIPHER_HEADER_SIZE);
	if (m_pStream)
		m_streamCap = m_bufferSize + PT_CIPHER_HEADER_SIZE;
	m_pReadPacket = (unsigned char*)malloc(m_bufferSize);
}

CPtWebRelayClient::~CPtWebRelayClient()
{
	Cleanup();
	while (m_pSendHead)
	{
		QueuedPack* pNext = m_pSendHead->pNext;
		free(m_pSendHead->pData);
		free(m_pSendHead);
		m_pSendHead = pNext;
	}
	free(m_pStream);
	free(m_pReadPacket);
}

//---------------------------------------------------------------------------
// IUnknown (single-threaded on web: plain ++/-- instead of Interlocked*)
//---------------------------------------------------------------------------
STDMETHODIMP CPtWebRelayClient::QueryInterface(REFIID riid, void** ppv)
{
	if (riid == IID_IUnknown)
	{
		AddRef();
		*ppv = dynamic_cast<IUnknown*>(this);
	}
	else if (riid == IID_IESClient)
	{
		AddRef();
		*ppv = dynamic_cast<IClient*>(this);
	}
	else
	{
		*ppv = NULL;
		return E_NOINTERFACE;
	}
	return S_OK;
}

STDMETHODIMP_(ULONG) CPtWebRelayClient::AddRef()
{
	return (ULONG)(++m_lRefCount);
}

STDMETHODIMP_(ULONG) CPtWebRelayClient::Release()
{
	if (--m_lRefCount > 0)
		return (ULONG)m_lRefCount;
	delete this;
	return 0L;
}

//---------------------------------------------------------------------------
// IClient
//---------------------------------------------------------------------------
STDMETHODIMP CPtWebRelayClient::Startup()
{
	// The Win32 transport spawns its worker thread here. The web transport
	// is driven by WebSocket callbacks on the main thread: nothing to do.
	return S_OK;
}

STDMETHODIMP CPtWebRelayClient::Cleanup()
{
	if (m_socket)
	{
		emscripten_websocket_close(m_socket, 1000, "cleanup");
		emscripten_websocket_delete(m_socket);
		m_socket = 0;
	}
	m_wsOpen = false;
	m_state = stateIdle;
	m_streamUsed = 0;
	m_readPacketUsed = 0;
	return S_OK;
}

STDMETHODIMP CPtWebRelayClient::ConnectTo(
	const char * const &pAddressToConnectServer,
	unsigned short usPortToConnectServer)
{
	if (!pAddressToConnectServer || !*pAddressToConnectServer)
		return E_FAIL;
	if (m_state == stateConnecting || m_state == stateAwaitCipher ||
		m_state == stateConnected)
		return E_FAIL;	// one connection per object, like CGameClient

	char szUrl[1024];
	const int nUrlLen = ptw_js_relay_url(pAddressToConnectServer,
		usPortToConnectServer, szUrl, (int)sizeof(szUrl));
	if (nUrlLen <= 0 || nUrlLen >= (int)sizeof(szUrl))
	{
		printf("[rainbow-web] relay url failed for %s:%u\n",
			pAddressToConnectServer, (unsigned)usPortToConnectServer);
		return E_FAIL;
	}
	szUrl[nUrlLen] = '\0';

	// emsdk 7.0.1: emscripten_websocket_new takes a create-attributes
	// struct (the old (url, protocols) two-argument form no longer exists).
	EmscriptenWebSocketCreateAttributes wsAttrs;
	emscripten_websocket_init_create_attributes(&wsAttrs);
	wsAttrs.url = szUrl;
	wsAttrs.protocols = NULL;
	wsAttrs.createOnMainThread = true;
	m_socket = emscripten_websocket_new(&wsAttrs);
	if (!m_socket)
		return E_FAIL;

	emscripten_websocket_set_onopen_callback_on_thread(m_socket, this,
		&CPtWebRelayClient::OnWsOpen,
		EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD);
	emscripten_websocket_set_onmessage_callback_on_thread(m_socket, this,
		&CPtWebRelayClient::OnWsMessage,
		EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD);
	emscripten_websocket_set_onerror_callback_on_thread(m_socket, this,
		&CPtWebRelayClient::OnWsError,
		EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD);
	emscripten_websocket_set_onclose_callback_on_thread(m_socket, this,
		&CPtWebRelayClient::OnWsClose,
		EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD);

	m_state = stateConnecting;
	m_wsOpen = false;
	m_closeFired = false;
	m_streamUsed = 0;
	m_connectStartMs = emscripten_get_now();
	printf("[rainbow-web] connecting %s:%u via relay\n",
		pAddressToConnectServer, (unsigned)usPortToConnectServer);
	// Non-blocking: S_OK means "connection started". Establishment is
	// signalled by enumServerConnectCreate after the cipher header
	// verifies; failure by enumServerConnectClose. See header contract.
	return S_OK;
}

STDMETHODIMP CPtWebRelayClient::RegisterMsgFilter(
	LPVOID lpParam, CALLBACK_CLIENT_EVENT pfnEventNotify)
{
	m_lpCallBackParam = lpParam;
	m_pfnCallbackClientEvent = pfnEventNotify;
	return S_OK;
}

STDMETHODIMP CPtWebRelayClient::SendPackToServer(
	const void * const pData, const size_t &datalength)
{
	// Same validation as PhongThanClientSend.inl.
	const size_t headerSize = sizeof(WORD);
	if (!pData || datalength == 0 || datalength > 65535u - headerSize)
		return E_FAIL;
	if (headerSize + datalength > m_bufferSize)
		return E_FAIL;
	if (m_state == stateIdle || m_state == stateClosed)
		return E_FAIL;

	if (m_state != stateConnected)
	{
		// Cipher header not verified yet: queue the payload UNENCODED.
		// Encoding happens in FlushSendQueue, in FIFO order, so the
		// cipher state and the wire order stay one ordered sequence.
		// (Also enforces the connect deadline opportunistically.)
		if (emscripten_get_now() - m_connectStartMs >
			PT_WEB_CONNECT_TIMEOUT_MS)
		{
			FailConnection();
			return E_FAIL;
		}
		QueuedPack* pPack = (QueuedPack*)malloc(sizeof(QueuedPack));
		if (!pPack)
			return E_OUTOFMEMORY;
		pPack->pData = (unsigned char*)malloc(datalength);
		if (!pPack->pData)
		{
			free(pPack);
			return E_OUTOFMEMORY;
		}
		memcpy(pPack->pData, pData, datalength);
		pPack->length = datalength;
		pPack->pNext = NULL;
		if (m_pSendTail)
			m_pSendTail->pNext = pPack;
		else
			m_pSendHead = pPack;
		m_pSendTail = pPack;
		return S_OK;
	}

	return SendFramedEncoded((const unsigned char*)pData, datalength)
		? S_OK : E_FAIL;
}

STDMETHODIMP_(const void *) CPtWebRelayClient::GetPackFromServer(
	size_t &datalength)
{
	datalength = 0;
	m_readPacketUsed = 0;

	if (m_state == stateAwaitCipher)
	{
		if (!VerifyCipherHeader())
		{
			if (emscripten_get_now() - m_connectStartMs >
				PT_WEB_CONNECT_TIMEOUT_MS)
				FailConnection();
			return NULL;
		}
		// fall through: stream may already hold a full packet
	}
	if (m_state != stateConnected)
		return NULL;

	// WORD framing, exactly like ClientStage::ProcessDataStream: the
	// WORD is the TOTAL frame size including its own 2 bytes. A partial
	// frame stays buffered (TCP stream semantics over WS messages).
	if (m_streamUsed < sizeof(WORD) + 1)
		return NULL;
	WORD wFrameSize = 0;
	memcpy(&wFrameSize, m_pStream, sizeof(WORD));
	if (wFrameSize < sizeof(WORD) + 1 ||
		wFrameSize - sizeof(WORD) > m_bufferSize)
	{
		// Corrupt stream (the original outputs "Too much data!" and
		// shuts the connection down in the analogous case).
		printf("[rainbow-web] bad stream, closing\n");
		FailConnection();
		return NULL;
	}
	if (m_streamUsed < (size_t)wFrameSize)
		return NULL;	// partial frame: wait for more bytes

	const size_t payloadLen = (size_t)wFrameSize - sizeof(WORD);
	memcpy(m_pReadPacket, m_pStream + sizeof(WORD), payloadLen);
	memmove(m_pStream, m_pStream + wFrameSize, m_streamUsed - wFrameSize);
	m_streamUsed -= wFrameSize;

	// Decode in place, through the same wrapper the original uses.
	KSG_DecodeBuf(payloadLen, m_pReadPacket, &m_uServerKey);

	m_readPacketUsed = payloadLen;
	datalength = payloadLen;
	return m_pReadPacket;
}

STDMETHODIMP CPtWebRelayClient::Shutdown()
{
	// Analogue of CGameClient::Shutdown -> StopConnections, which ends in
	// OnStopConnections firing enumServerConnectClose.
	const bool bWasActive = (m_state == stateConnecting ||
		m_state == stateAwaitCipher || m_state == stateConnected);
	if (m_socket)
	{
		emscripten_websocket_close(m_socket, 1000, "shutdown");
		emscripten_websocket_delete(m_socket);
		m_socket = 0;
	}
	m_wsOpen = false;
	m_state = stateClosed;
	if (bWasActive && !m_closeFired)
	{
		m_closeFired = true;
		FireEvent(enumServerConnectClose);
	}
	return S_OK;
}

//---------------------------------------------------------------------------
// WebSocket callbacks
//---------------------------------------------------------------------------
EM_BOOL CPtWebRelayClient::OnWsOpen(int /*eventType*/,
	const EmscriptenWebSocketOpenEvent* /*pEvent*/, void* userData)
{
	CPtWebRelayClient* pSelf = (CPtWebRelayClient*)userData;
	if (pSelf->m_state == stateConnecting)
	{
		pSelf->m_wsOpen = true;
		pSelf->m_state = stateAwaitCipher;
	}
	return EM_TRUE;
}

EM_BOOL CPtWebRelayClient::OnWsMessage(int /*eventType*/,
	const EmscriptenWebSocketMessageEvent* pEvent, void* userData)
{
	CPtWebRelayClient* pSelf = (CPtWebRelayClient*)userData;
	if (pEvent->isText)	// emsdk 7.0.1: field is isText (was isBinary in the step-3 stub)
	{
		// The relay only carries raw game bytes; a text frame means the
		// peer is not the relay. Ignore it rather than corrupting the
		// byte stream.
		return EM_TRUE;
	}
	pSelf->HandleBytes((const unsigned char*)pEvent->data,
		(size_t)pEvent->numBytes);
	return EM_TRUE;
}

EM_BOOL CPtWebRelayClient::OnWsError(int /*eventType*/,
	const EmscriptenWebSocketErrorEvent* /*pEvent*/, void* userData)
{
	CPtWebRelayClient* pSelf = (CPtWebRelayClient*)userData;
	pSelf->FailConnection();
	return EM_TRUE;
}

EM_BOOL CPtWebRelayClient::OnWsClose(int /*eventType*/,
	const EmscriptenWebSocketCloseEvent* /*pEvent*/, void* userData)
{
	CPtWebRelayClient* pSelf = (CPtWebRelayClient*)userData;
	if (pSelf->m_state != stateClosed && pSelf->m_state != stateIdle)
		pSelf->FailConnection();
	return EM_TRUE;
}

//---------------------------------------------------------------------------
// Internals
//---------------------------------------------------------------------------
void CPtWebRelayClient::HandleBytes(const unsigned char* pData, size_t length)
{
	if (m_state != stateAwaitCipher && m_state != stateConnected)
		return;
	if (length == 0)
		return;
	if (m_streamUsed + length > m_streamCap)
	{
		printf("[rainbow-web] bad stream, closing\n");
		FailConnection();
		return;
	}
	memcpy(m_pStream + m_streamUsed, pData, length);
	m_streamUsed += length;

	if (m_state == stateAwaitCipher)
		VerifyCipherHeader();
}

bool CPtWebRelayClient::VerifyCipherHeader()
{
	if (m_state != stateAwaitCipher)
		return m_state == stateConnected;
	if (m_streamUsed < PT_CIPHER_HEADER_SIZE)
		return false;	// header split across messages: keep buffering

	// Layout: WORD wLen followed by ACCOUNT_BEGIN (Cipher.h, pack 1) --
	// the same 34 bytes WaitAndVerifyCipher recv()s in SocketClient.cpp.
	ACCOUNT_BEGIN accountBegin;
	memcpy(&accountBegin, m_pStream + sizeof(WORD), sizeof(ACCOUNT_BEGIN));

	if (accountBegin.ProtocolType != CIPHER_PROTOCOL_TYPE)
	{
		printf("[rainbow-web] bad cipher header\n");
		FailConnection();
		return false;
	}
	if (accountBegin.Mode != 0)
	{
		printf("[rainbow-web] bad cipher header\n");
		FailConnection();
		return false;
	}

	m_uServerKey = ~(accountBegin.ServerKey);
	m_uClientKey = ~(accountBegin.ClientKey);

	memmove(m_pStream, m_pStream + PT_CIPHER_HEADER_SIZE,
		m_streamUsed - PT_CIPHER_HEADER_SIZE);
	m_streamUsed -= PT_CIPHER_HEADER_SIZE;

	m_state = stateConnected;
	printf("[rainbow-web] connected\n");
	FireEvent(enumServerConnectCreate);
	FlushSendQueue();
	return true;
}

bool CPtWebRelayClient::SendFramedEncoded(
	const unsigned char* pPayload, size_t length)
{
	if (!m_wsOpen || m_state != stateConnected)
		return false;
	const size_t headerSize = sizeof(WORD);
	const size_t packetSize = headerSize + length;
	unsigned char* pFrame = (unsigned char*)malloc(packetSize);
	if (!pFrame)
		return false;
	const WORD frameSize = (WORD)packetSize;
	memcpy(pFrame, &frameSize, headerSize);
	memcpy(pFrame + headerSize, pPayload, length);
	KSG_EncodeBuf(length, pFrame + headerSize, &m_uClientKey);
	const EMSCRIPTEN_RESULT result =
		emscripten_websocket_send_binary(m_socket, pFrame, (uint32_t)packetSize);
	free(pFrame);
	return result == EMSCRIPTEN_RESULT_SUCCESS;
}

bool CPtWebRelayClient::FlushSendQueue()
{
	while (m_pSendHead)
	{
		QueuedPack* pPack = m_pSendHead;
		if (!SendFramedEncoded(pPack->pData, pPack->length))
			return false;	// keep the rest queued, order preserved
		m_pSendHead = pPack->pNext;
		if (!m_pSendHead)
			m_pSendTail = NULL;
		free(pPack->pData);
		free(pPack);
	}
	return true;
}

void CPtWebRelayClient::FireEvent(unsigned long ulEventType)
{
	if (m_pfnCallbackClientEvent)
		m_pfnCallbackClientEvent(m_lpCallBackParam, ulEventType);
}

void CPtWebRelayClient::FailConnection()
{
	const bool bWasActive = (m_state == stateConnecting ||
		m_state == stateAwaitCipher || m_state == stateConnected);
	if (m_socket)
	{
		emscripten_websocket_close(m_socket, 1000, "failed");
		emscripten_websocket_delete(m_socket);
		m_socket = 0;
	}
	m_wsOpen = false;
	m_state = stateClosed;
	if (bWasActive && !m_closeFired)
	{
		m_closeFired = true;
		FireEvent(enumServerConnectClose);
	}
}

//---------------------------------------------------------------------------
// Static client factory (phase A) -- same shape as CPtClientFactory in
// PtEmbeddedTransport.cpp (offline build). SetEnvironment() records the
// packet capacity (the client passes 1024 * 512); CreateClientInterface()
// creates CPtWebRelayClient objects with that capacity.
//---------------------------------------------------------------------------
class CPtWebClientFactory : public IClientFactory
{
public:
	CPtWebClientFactory() : m_nRef(1), m_bufferSize(8192) {}

	STDMETHODIMP QueryInterface(REFIID riid, void** ppv)
	{
		if (!ppv)
			return E_POINTER;
		*ppv = NULL;
		if (riid == IID_IUnknown || riid == IID_IClientFactory)
		{
			*ppv = static_cast<IClientFactory*>(this);
			AddRef();
			return S_OK;
		}
		return E_NOINTERFACE;
	}
	STDMETHODIMP_(ULONG) AddRef() { return ++m_nRef; }
	STDMETHODIMP_(ULONG) Release()
	{
		LONG n = --m_nRef;
		if (n <= 0)
			delete this;
		return (ULONG)n;
	}
	STDMETHODIMP SetEnvironment(const size_t& bufferSize)
	{
		if (bufferSize > 0)
			m_bufferSize = bufferSize;
		return S_OK;
	}
	STDMETHODIMP CreateClientInterface(REFIID riid, void** ppv)
	{
		if (!ppv)
			return E_POINTER;
		*ppv = NULL;
		if (riid != IID_IESClient && riid != IID_IUnknown)
			return E_NOINTERFACE;
		CPtWebRelayClient* pClient = new CPtWebRelayClient(m_bufferSize);
		if (!pClient)
			return E_OUTOFMEMORY;
		pClient->AddRef();	// ctor refcount is 0; hand the caller one ref
		*ppv = static_cast<IClient*>(pClient);
		return S_OK;
	}

private:
	LONG	m_nRef;
	size_t	m_bufferSize;
};

IClientFactory* PtWeb_CreateClientFactory()
{
	return new CPtWebClientFactory();
}

#endif // defined(__EMSCRIPTEN__)
