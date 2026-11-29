// Behaviour test for PtWebRelayClient (step 3), compiled with
// g++ -D__EMSCRIPTEN__ against the stubs in tests/stubs and the REAL
// KSG_EncodeDecode.cpp from the game source. See REPORT.md.
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <string>
#include <vector>

#include "PtWebRelayClient.h"
#include "Cipher.h"
#include "KSG_EncodeDecode.h"
#include "fake_websocket.h"

// JS import provided by the test, following the documented contract.
extern "C" int ptw_js_relay_url(const char* host, unsigned short port,
	char* outUrl, int outUrlSize)
{
	const int n = snprintf(outUrl, (size_t)outUrlSize,
		"wss://game.example/tcp?host=%s&port=%u", host, (unsigned)port);
	return (n < outUrlSize) ? n : -1;
}

static int g_checks = 0, g_failed = 0;
#define CHECK(cond, name) do { \
	++g_checks; \
	if (cond) printf("PASS %s\n", name); \
	else { ++g_failed; printf("FAIL %s (line %d)\n", name, __LINE__); } \
} while (0)

static std::vector<unsigned long> g_events;
static void RecordEvent(LPVOID, const unsigned long& ulEventType)
{
	g_events.push_back(ulEventType);
}

// Build the 34-byte cipher header the game server sends first.
// desiredServerKey/desiredClientKey are the values the client must end
// up with (it stores the bitwise NOT of the wire fields).
static std::vector<unsigned char> MakeCipherHeader(
	unsigned desiredServerKey, unsigned desiredClientKey,
	unsigned char protocolType = CIPHER_PROTOCOL_TYPE, unsigned char mode = 0)
{
	std::vector<unsigned char> out(sizeof(WORD) + sizeof(ACCOUNT_BEGIN), 0);
	const WORD wLen = (WORD)out.size();
	memcpy(out.data(), &wLen, sizeof(WORD));
	ACCOUNT_BEGIN ab;
	memset(&ab, 0, sizeof(ab));
	ab.ProtocolType = protocolType;
	ab.Mode = mode;
	ab.ServerKey = ~desiredServerKey;
	ab.ClientKey = ~desiredClientKey;
	memcpy(out.data() + sizeof(WORD), &ab, sizeof(ab));
	return out;
}

// Frame + encode a server->client payload exactly like the server side
// of the original protocol (WORD total length, KSG over the payload).
static std::vector<unsigned char> MakeServerFrame(
	const unsigned char* payload, size_t len, unsigned serverKey)
{
	std::vector<unsigned char> out(sizeof(WORD) + len);
	const WORD wLen = (WORD)out.size();
	memcpy(out.data(), &wLen, sizeof(WORD));
	memcpy(out.data() + sizeof(WORD), payload, len);
	unsigned key = serverKey;
	KSG_EncodeBuf(len, out.data() + sizeof(WORD), &key);
	return out;
}

int main()
{
	CHECK(sizeof(ACCOUNT_BEGIN) == 32, "ACCOUNT_BEGIN is 32 bytes packed");

	const unsigned SERVER_KEY = 0x11223344u;
	const unsigned CLIENT_KEY = 0x55667788u;

	// ---------- happy path ----------
	CPtWebRelayClient* pClient = new CPtWebRelayClient(8192);
	pClient->AddRef();
	CHECK(pClient->Startup() == S_OK, "Startup S_OK");
	g_events.clear();
	pClient->RegisterMsgFilter(NULL, RecordEvent);

	unsigned char dummy = 0x42;
	size_t n = 0;
	CHECK(pClient->SendPackToServer(&dummy, 1) == E_FAIL,
		"SendPack before ConnectTo fails");
	CHECK(pClient->ConnectTo("125.253.114.252", 5622) == S_OK,
		"ConnectTo returns S_OK (non-blocking)");
	const int h = fake_ws_last_handle();
	CHECK(fake_ws_url(h) == "wss://game.example/tcp?host=125.253.114.252&port=5622",
		"relay URL built via ptw_js_relay_url");

	// Send before the cipher header: must queue, not emit bytes.
	const unsigned char payloadA[] = { 0x10, 0x20, 0x30, 0x40, 0x50, 0x60, 0x70 };
	CHECK(pClient->SendPackToServer(payloadA, sizeof(payloadA)) == S_OK,
		"SendPack before cipher queued");
	fake_ws_open(h);
	CHECK(fake_ws_sent(h).empty(), "nothing on wire before cipher header");

	// Cipher header split across two messages.
	std::vector<unsigned char> header = MakeCipherHeader(SERVER_KEY, CLIENT_KEY);
	fake_ws_message(h, header.data(), 10);
	CHECK(g_events.empty(), "no Create event on partial cipher header");
	CHECK(pClient->GetPackFromServer(n) == NULL && n == 0,
		"GetPack empty while awaiting cipher");
	fake_ws_message(h, header.data() + 10, header.size() - 10);
	CHECK(g_events.size() == 1 && g_events[0] == enumServerConnectCreate,
		"Create event after cipher verified");

	// Queued payload flushed, framed + encoded with the client key.
	std::vector<unsigned char> sent = fake_ws_sent(h);
	CHECK(sent.size() == sizeof(WORD) + sizeof(payloadA),
		"queued pack flushed after cipher");
	WORD wLen = 0;
	memcpy(&wLen, sent.data(), sizeof(WORD));
	CHECK(wLen == (WORD)sent.size(), "flushed frame WORD = total size");
	{
		std::vector<unsigned char> decoded(sent.begin() + sizeof(WORD), sent.end());
		unsigned key = CLIENT_KEY;
		KSG_DecodeBuf(decoded.size(), decoded.data(), &key);
		CHECK(decoded.size() == sizeof(payloadA) &&
			memcmp(decoded.data(), payloadA, sizeof(payloadA)) == 0,
			"flushed payload decodes to original with client key");
	}

	// Incoming packet split across three messages -> partial recv.
	const unsigned char payloadB[] = { 9, 8, 7, 6, 5, 4, 3, 2, 1, 0, 99, 98 };
	std::vector<unsigned char> frameB = MakeServerFrame(payloadB, sizeof(payloadB), SERVER_KEY);
	fake_ws_message(h, frameB.data(), 3);
	CHECK(pClient->GetPackFromServer(n) == NULL, "partial frame (3B) -> no pack");
	fake_ws_message(h, frameB.data() + 3, 5);
	CHECK(pClient->GetPackFromServer(n) == NULL, "partial frame (8B) -> no pack");
	fake_ws_message(h, frameB.data() + 8, frameB.size() - 8);
	const void* pPack = pClient->GetPackFromServer(n);
	CHECK(pPack && n == sizeof(payloadB) &&
		memcmp(pPack, payloadB, sizeof(payloadB)) == 0,
		"complete frame decoded and returned whole");
	CHECK(pClient->GetPackFromServer(n) == NULL && n == 0,
		"second GetPack empty (one packet per call)");

	// Two frames coalesced in one message -> returned in order.
	const unsigned char payloadC[] = { 1, 1, 2, 3, 5 };
	const unsigned char payloadD[] = { 8, 13, 21 };
	std::vector<unsigned char> both = MakeServerFrame(payloadC, sizeof(payloadC), SERVER_KEY);
	std::vector<unsigned char> frameD = MakeServerFrame(payloadD, sizeof(payloadD), SERVER_KEY);
	both.insert(both.end(), frameD.begin(), frameD.end());
	fake_ws_message(h, both.data(), both.size());
	pPack = pClient->GetPackFromServer(n);
	CHECK(pPack && n == sizeof(payloadC) && memcmp(pPack, payloadC, sizeof(payloadC)) == 0,
		"coalesced frame 1 in order");
	pPack = pClient->GetPackFromServer(n);
	CHECK(pPack && n == sizeof(payloadD) && memcmp(pPack, payloadD, sizeof(payloadD)) == 0,
		"coalesced frame 2 in order");

	// Oversize payload rejected like PhongThanClientSend.inl.
	std::vector<unsigned char> big(8192, 0xAB);
	CHECK(pClient->SendPackToServer(big.data(), big.size()) == E_FAIL,
		"payload larger than packet capacity rejected");

	// Server-initiated close -> Close event exactly once.
	g_events.clear();
	fake_ws_close_event(h);
	fake_ws_close_event(h);
	CHECK(g_events.size() == 1 && g_events[0] == enumServerConnectClose,
		"Close event fired exactly once on server close");
	CHECK(pClient->SendPackToServer(&dummy, 1) == E_FAIL,
		"SendPack after close fails");
	pClient->Release();

	// ---------- bad cipher protocol type ----------
	CPtWebRelayClient* pBad = new CPtWebRelayClient(8192);
	pBad->AddRef();
	pBad->RegisterMsgFilter(NULL, RecordEvent);
	g_events.clear();
	pBad->ConnectTo("125.253.114.252", 6666);
	const int hBad = fake_ws_last_handle();
	fake_ws_open(hBad);
	std::vector<unsigned char> badHeader =
		MakeCipherHeader(SERVER_KEY, CLIENT_KEY, 0x21 /* wrong type */);
	fake_ws_message(hBad, badHeader.data(), badHeader.size());
	CHECK(g_events.size() == 1 && g_events[0] == enumServerConnectClose,
		"bad cipher ProtocolType -> Close, no Create");
	pBad->Release();

	// ---------- bad cipher mode ----------
	CPtWebRelayClient* pMode = new CPtWebRelayClient(8192);
	pMode->AddRef();
	pMode->RegisterMsgFilter(NULL, RecordEvent);
	g_events.clear();
	pMode->ConnectTo("125.253.114.252", 6666);
	const int hMode = fake_ws_last_handle();
	fake_ws_open(hMode);
	std::vector<unsigned char> modeHeader =
		MakeCipherHeader(SERVER_KEY, CLIENT_KEY, CIPHER_PROTOCOL_TYPE, 1);
	fake_ws_message(hMode, modeHeader.data(), modeHeader.size());
	CHECK(g_events.size() == 1 && g_events[0] == enumServerConnectClose,
		"cipher Mode != 0 -> Close, no Create");
	pMode->Release();

	// ---------- connect timeout (checked from GetPack polling) ----------
	CPtWebRelayClient* pSlow = new CPtWebRelayClient(8192);
	pSlow->AddRef();
	pSlow->RegisterMsgFilter(NULL, RecordEvent);
	g_events.clear();
	fake_set_now_ms(1000);
	pSlow->ConnectTo("125.253.114.252", 5622);
	const int hSlow = fake_ws_last_handle();
	fake_ws_open(hSlow);
	fake_set_now_ms(1000 + 31000);
	CHECK(pSlow->GetPackFromServer(n) == NULL &&
		g_events.size() == 1 && g_events[0] == enumServerConnectClose,
		"cipher timeout -> Close fired from GetPack poll");
	fake_set_now_ms(0);
	pSlow->Release();

	// ---------- IUnknown ----------
	CPtWebRelayClient* pCom = new CPtWebRelayClient(8192);
	pCom->AddRef();	// refcount 1, as the factory would hold
	void* ppv = NULL;
	CHECK(pCom->QueryInterface(IID_IESClient, &ppv) == S_OK && ppv == (IClient*)pCom,
		"QueryInterface(IID_IESClient)");
	((IClient*)ppv)->Release();	// back to 1
	CHECK(pCom->QueryInterface(IID_IClientFactory, &ppv) == E_NOINTERFACE && ppv == NULL,
		"QueryInterface(other) -> E_NOINTERFACE");
	pCom->Release();	// 0 -> deletes the object

	printf("TOTAL %d/%d passed\n", g_checks - g_failed, g_checks);
	return g_failed ? 1 : 0;
}
