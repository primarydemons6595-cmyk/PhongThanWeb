// In-process fake of the Emscripten WebSocket API used by the test.
#include <emscripten/websocket.h>
#include <emscripten/emscripten.h>
#include "fake_websocket.h"
#include <map>
#include <string.h>

struct FakeWs
{
	std::string url;
	void* userData = nullptr;
	emscripten_websocket_open_callback_on_thread onOpen = nullptr;
	emscripten_websocket_message_callback_on_thread onMessage = nullptr;
	emscripten_websocket_error_callback_on_thread onError = nullptr;
	emscripten_websocket_close_callback_on_thread onClose = nullptr;
	std::vector<unsigned char> sent;
	int sentMessages = 0;
	bool closed = false;
};

static std::map<int, FakeWs> g_sockets;
static int g_nextHandle = 1;
static double g_nowMs = 0;

extern "C" {

double emscripten_get_now() { return g_nowMs; }

EMSCRIPTEN_WEBSOCKET_T emscripten_websocket_new(const char* url, const char* /*protocols*/)
{
	const int handle = g_nextHandle++;
	g_sockets[handle].url = url ? url : "";
	return handle;
}

EMSCRIPTEN_RESULT emscripten_websocket_set_onopen_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T s, void* userData,
	emscripten_websocket_open_callback_on_thread cb, EM_CALLBACK_THREAD_CONTEXT)
{
	g_sockets[s].userData = userData; g_sockets[s].onOpen = cb;
	return EMSCRIPTEN_RESULT_SUCCESS;
}
EMSCRIPTEN_RESULT emscripten_websocket_set_onmessage_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T s, void* userData,
	emscripten_websocket_message_callback_on_thread cb, EM_CALLBACK_THREAD_CONTEXT)
{
	g_sockets[s].userData = userData; g_sockets[s].onMessage = cb;
	return EMSCRIPTEN_RESULT_SUCCESS;
}
EMSCRIPTEN_RESULT emscripten_websocket_set_onerror_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T s, void* userData,
	emscripten_websocket_error_callback_on_thread cb, EM_CALLBACK_THREAD_CONTEXT)
{
	g_sockets[s].userData = userData; g_sockets[s].onError = cb;
	return EMSCRIPTEN_RESULT_SUCCESS;
}
EMSCRIPTEN_RESULT emscripten_websocket_set_onclose_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T s, void* userData,
	emscripten_websocket_close_callback_on_thread cb, EM_CALLBACK_THREAD_CONTEXT)
{
	g_sockets[s].userData = userData; g_sockets[s].onClose = cb;
	return EMSCRIPTEN_RESULT_SUCCESS;
}

EMSCRIPTEN_RESULT emscripten_websocket_send_binary(
	EMSCRIPTEN_WEBSOCKET_T s, void* buffer, uint32_t length)
{
	FakeWs& ws = g_sockets[s];
	if (ws.closed)
		return EMSCRIPTEN_RESULT_FAILED;
	const unsigned char* p = (const unsigned char*)buffer;
	ws.sent.insert(ws.sent.end(), p, p + length);
	ws.sentMessages++;
	return EMSCRIPTEN_RESULT_SUCCESS;
}

EMSCRIPTEN_RESULT emscripten_websocket_close(
	EMSCRIPTEN_WEBSOCKET_T s, unsigned short, const char*)
{
	g_sockets[s].closed = true;
	return EMSCRIPTEN_RESULT_SUCCESS;
}

EMSCRIPTEN_RESULT emscripten_websocket_delete(EMSCRIPTEN_WEBSOCKET_T s)
{
	g_sockets[s].closed = true;
	return EMSCRIPTEN_RESULT_SUCCESS;
}

} // extern "C"

int fake_ws_last_handle() { return g_nextHandle - 1; }
std::string fake_ws_url(int handle) { return g_sockets[handle].url; }

void fake_ws_open(int handle)
{
	FakeWs& ws = g_sockets[handle];
	EmscriptenWebSocketOpenEvent ev; ev.socket = handle;
	if (ws.onOpen) ws.onOpen(0, &ev, ws.userData);
}

void fake_ws_message(int handle, const void* data, size_t length, bool isBinary)
{
	FakeWs& ws = g_sockets[handle];
	EmscriptenWebSocketMessageEvent ev;
	ev.socket = handle;
	ev.data = const_cast<void*>(data);
	ev.numBytes = (uint32_t)length;
	ev.isBinary = isBinary;
	if (ws.onMessage) ws.onMessage(0, &ev, ws.userData);
}

void fake_ws_close_event(int handle)
{
	FakeWs& ws = g_sockets[handle];
	EmscriptenWebSocketCloseEvent ev;
	memset(&ev, 0, sizeof(ev));
	ev.socket = handle; ev.code = 1006; ev.wasClean = EM_FALSE;
	if (ws.onClose) ws.onClose(0, &ev, ws.userData);
}

std::vector<unsigned char> fake_ws_sent(int handle) { return g_sockets[handle].sent; }
int fake_ws_sent_message_count(int handle) { return g_sockets[handle].sentMessages; }
bool fake_ws_is_closed(int handle) { return g_sockets[handle].closed; }
void fake_set_now_ms(double ms) { g_nowMs = ms; }
