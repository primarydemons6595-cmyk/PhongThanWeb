//---------------------------------------------------------------------------
// PtWebRelayClient.h -- WebSocket relay transport implementing IClient
// (step 3 of the Emscripten/Web port). Only compiled in the __EMSCRIPTEN__
// branch; the Win32 build never sees this file's contents.
//
// WHY A NEW IClient INSTEAD OF PATCHING CGameClient:
//   CGameClient (ClientStage.cpp) derives from CSocketClient
//   (MultiServer/Common/SocketClient.cpp), a Win32 IOCP/event-select thread
//   class. Its value is NOT the socket itself but the protocol layers above
//   it, which this file re-implements 1:1 on top of a byte stream:
//     - cipher header handshake: CSocketClient::StartConnections() calls
//       WaitAndVerifyCipher() (SocketClient.cpp:93, :556), which recv()s
//       exactly sizeof(WORD)+sizeof(ACCOUNT_BEGIN) = 34 bytes, requires
//       ACCOUNT_BEGIN.ProtocolType == CIPHER_PROTOCOL_TYPE (0x20, Cipher.h)
//       and Mode == 0, then sets
//         m_uServerKey = ~ACCOUNT_BEGIN.ServerKey
//         m_uClientKey = ~ACCOUNT_BEGIN.ClientKey
//     - framing: every packet on the wire is WORD totalLength (including
//       the 2 header bytes) + payload (ClientStage.cpp GetMessageSize /
//       ProcessDataStream; send side PhongThanClientSend.inl).
//     - payload cipher: KSG_EncodeBuf on send / KSG_DecodeBuf on receive
//       (PhongThanClientSend.inl:27, ClientStage.cpp:249), called through
//       the wrappers in KSG_EncodeDecode.h exactly like the original, so
//       key-state behaviour (the wrappers pass a local copy of the key) is
//       inherited unchanged.
//   The only thing replaced is the byte stream under those layers:
//   Winsock TCP -> one WebSocket to a relay proxy that forwards raw bytes
//   to the original TCP server. The relay carries opaque bytes; the cipher
//   header and the KSG cipher stay end-to-end between this client and the
//   game server, exactly as with FS Seaweed's "[rainbow-web]" logs.
//
// TRANSPORT CHOICE: the official Emscripten WebSocket API
// (<emscripten/websocket.h>, linked with -lwebsocket.js) instead of custom
// ptw_js_* imports for every operation -- it is maintained upstream, works
// on the main thread with callbacks, and leaves exactly ONE custom JS
// import (the relay URL builder below), mirroring step 2's single
// ptw_js_present import.
//
// CONTRACT (C++ -> JS), version 1:
//   extern "C" int ptw_js_relay_url(const char* host, unsigned short port,
//                                   char* outUrl, int outUrlSize);
//   - JS writes the NUL-terminated relay URL for (host, port) into outUrl
//     and returns its length (excluding NUL), or -1 on failure.
//   - Expected JS behaviour (like the reference build):
//       (location.protocol === 'https:' ? 'wss://' : 'ws://')
//         + location.host + '/tcp?host=' + encodeURIComponent(host)
//         + '&port=' + port
//   - Provided by the web shell through --js-library in a later step;
//     intentionally undefined in this step.
//
// SEMANTIC DIFFERENCES FROM THE WIN32 TRANSPORT (deliberate, documented):
//   - ConnectTo() is NON-BLOCKING on web. The Win32 version blocks inside
//     StartConnections() until the cipher header has been verified.
//     A browser main thread cannot block, so ConnectTo() returns S_OK once
//     the WebSocket is created; the connection is only "established" when
//     the cipher header verifies, at which point the registered callback
//     fires enumServerConnectCreate (the same event the Win32 thread fires
//     from OnStartConnections). Failure (socket error/close, bad cipher
//     header, timeout) fires enumServerConnectClose once.
//   - SendPackToServer() before the cipher header verifies: payloads are
//     queued UNENCODED in FIFO order and encoded+sent, in order, when the
//     header arrives -- the rolling cipher state and wire order stay a
//     single ordered sequence, as PhongThanClientSend.inl requires.
//   - GetPackFromServer() returns one decoded packet per call (same as
//     the original ProcessDataStream path) or NULL with datalength = 0
//     when no complete packet is buffered yet.
//---------------------------------------------------------------------------
#ifndef PtWebRelayClient_H
#define PtWebRelayClient_H

#if defined(__EMSCRIPTEN__)

#include "Interface/IClient.h"
#include <emscripten/websocket.h>

#ifdef __cplusplus
extern "C" {
#endif

// Imported from JS (see contract above). Provided by the web shell through
// an Emscripten --js-library file in a later step; intentionally undefined
// in this step.
int ptw_js_relay_url(const char* host, unsigned short port,
                     char* outUrl, int outUrlSize);

#ifdef __cplusplus
}
#endif

// Static client factory for the web build (phase A). Mirrors
// PtEmbedded_CreateClientFactory() in the offline build: the returned
// IClientFactory remembers the buffer size passed to SetEnvironment()
// and hands out CPtWebRelayClient objects from CreateClientInterface().
// KNetConnectAgent::Initialize() (web branch) uses this instead of
// LoadLibrary("Rainbow.dll") + GetProcAddress("CreateInterface").
// Implemented at the bottom of PtWebRelayClient.cpp.
IClientFactory* PtWeb_CreateClientFactory();

class CPtWebRelayClient : public IClient
{
public:
	// bufferSize is the packet capacity, mirroring CClientFactory::
	// SetEnvironment / CGameClient's cache allocator size (the client
	// passes 1024 * 512 through the factory; 8192 is CGameClient's own
	// default when nothing is configured).
	explicit CPtWebRelayClient(size_t bufferSize = 8192);
	virtual ~CPtWebRelayClient();

	// IClient
	STDMETHOD( Startup )( );
	STDMETHOD( Cleanup )( );
	STDMETHOD( ConnectTo )( const char * const &pAddressToConnectServer,
		unsigned short usPortToConnectServer );
	STDMETHOD( RegisterMsgFilter )( LPVOID lpParam,
		CALLBACK_CLIENT_EVENT pfnEventNotify );
	STDMETHOD( SendPackToServer )( const void * const pData,
		const size_t &datalength );
	STDMETHOD_( const void *, GetPackFromServer )( size_t &datalength );
	STDMETHOD( Shutdown )( );

	// IUnknown
	STDMETHOD( QueryInterface )( REFIID riid, void** ppv );
	STDMETHOD_( ULONG, AddRef )( );
	STDMETHOD_( ULONG, Release )( );

private:
	// WebSocket callbacks (registered with userData = this). Signatures
	// match <emscripten/websocket.h> exactly.
	static EM_BOOL OnWsOpen(int eventType,
		const EmscriptenWebSocketOpenEvent* pEvent, void* userData);
	static EM_BOOL OnWsMessage(int eventType,
		const EmscriptenWebSocketMessageEvent* pEvent, void* userData);
	static EM_BOOL OnWsError(int eventType,
		const EmscriptenWebSocketErrorEvent* pEvent, void* userData);
	static EM_BOOL OnWsClose(int eventType,
		const EmscriptenWebSocketCloseEvent* pEvent, void* userData);

	void HandleBytes(const unsigned char* pData, size_t length);
	bool VerifyCipherHeader();	// consumes the 34-byte header if complete
	bool FlushSendQueue();		// encode + send queued payloads in order
	bool SendFramedEncoded(const unsigned char* pPayload, size_t length);
	void FireEvent(unsigned long ulEventType);
	void FailConnection();		// close socket, fire Close exactly once

private:
	enum State
	{
		stateIdle = 0,			// no socket
		stateConnecting,		// socket created, waiting for open
		stateAwaitCipher,		// socket open, waiting for cipher header
		stateConnected,			// cipher verified, packets flow
		stateClosed				// failed or shut down
	};

	long				m_lRefCount;
	size_t				m_bufferSize;

	LPVOID				m_lpCallBackParam;
	CALLBACK_CLIENT_EVENT m_pfnCallbackClientEvent;

	EMSCRIPTEN_WEBSOCKET_T m_socket;	// 0 = none (handles are > 0)
	State				m_state;
	bool				m_wsOpen;
	bool				m_closeFired;
	double				m_connectStartMs;

	unsigned			m_uServerKey;
	unsigned			m_uClientKey;

	// Byte-stream reassembly: WebSocket messages are appended here; the
	// WORD framing and the cipher header are consumed from the front.
	// (std containers are used instead of CIOBuffer: no Win32 allocator
	// exists on web, and packet sizes are bounded by m_bufferSize.)
	unsigned char*		m_pStream;
	size_t				m_streamUsed;
	size_t				m_streamCap;

	// One decoded packet, returned by GetPackFromServer (owned by this
	// object, valid until the next GetPackFromServer call -- same
	// contract as CGameClient::m_pReadBuffer).
	unsigned char*		m_pReadPacket;
	size_t				m_readPacketUsed;

	// Payloads queued (unencoded) before the cipher header verifies.
	struct QueuedPack
	{
		unsigned char*	pData;
		size_t			length;
		QueuedPack*		pNext;
	};
	QueuedPack*			m_pSendHead;
	QueuedPack*			m_pSendTail;

	CPtWebRelayClient(const CPtWebRelayClient& rhs);
	CPtWebRelayClient& operator=(const CPtWebRelayClient& rhs);
};

#endif // defined(__EMSCRIPTEN__)

#endif // PtWebRelayClient_H
