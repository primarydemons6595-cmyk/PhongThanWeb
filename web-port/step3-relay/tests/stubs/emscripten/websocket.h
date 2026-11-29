// Minimal <emscripten/websocket.h> stub for tests ONLY. Signatures mirror
// the real Emscripten header for the functions PtWebRelayClient uses; the
// implementation (fake_websocket.cpp) is an in-process fake the test
// drives by hand. NOT for a real build.
#ifndef PT_TEST_STUB_EMSCRIPTEN_WEBSOCKET_H
#define PT_TEST_STUB_EMSCRIPTEN_WEBSOCKET_H
#include <stddef.h>
#include <stdint.h>

typedef int EMSCRIPTEN_WEBSOCKET_T;
typedef bool EM_BOOL;
#define EM_TRUE true
#define EM_FALSE false
typedef int EMSCRIPTEN_RESULT;
#define EMSCRIPTEN_RESULT_SUCCESS 0
#define EMSCRIPTEN_RESULT_FAILED (-1)

typedef int EM_CALLBACK_THREAD_CONTEXT;
#define EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD 0
#define EM_CALLBACK_THREAD_CONTEXT_CALLING_THREAD 1

struct EmscriptenWebSocketOpenEvent { EMSCRIPTEN_WEBSOCKET_T socket; };
struct EmscriptenWebSocketMessageEvent
{
	EMSCRIPTEN_WEBSOCKET_T socket;
	void* data;
	uint32_t numBytes;
	EM_BOOL isBinary;
};
struct EmscriptenWebSocketErrorEvent { EMSCRIPTEN_WEBSOCKET_T socket; };
struct EmscriptenWebSocketCloseEvent
{
	EMSCRIPTEN_WEBSOCKET_T socket;
	unsigned short code;
	char reason[512];
	EM_BOOL wasClean;
};

typedef EM_BOOL (*emscripten_websocket_open_callback_on_thread)(
	int, const EmscriptenWebSocketOpenEvent*, void*);
typedef EM_BOOL (*emscripten_websocket_message_callback_on_thread)(
	int, const EmscriptenWebSocketMessageEvent*, void*);
typedef EM_BOOL (*emscripten_websocket_error_callback_on_thread)(
	int, const EmscriptenWebSocketErrorEvent*, void*);
typedef EM_BOOL (*emscripten_websocket_close_callback_on_thread)(
	int, const EmscriptenWebSocketCloseEvent*, void*);

#ifdef __cplusplus
extern "C" {
#endif
EMSCRIPTEN_WEBSOCKET_T emscripten_websocket_new(const char* url, const char* protocols);
EMSCRIPTEN_RESULT emscripten_websocket_set_onopen_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T, void*, emscripten_websocket_open_callback_on_thread, EM_CALLBACK_THREAD_CONTEXT);
EMSCRIPTEN_RESULT emscripten_websocket_set_onmessage_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T, void*, emscripten_websocket_message_callback_on_thread, EM_CALLBACK_THREAD_CONTEXT);
EMSCRIPTEN_RESULT emscripten_websocket_set_onerror_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T, void*, emscripten_websocket_error_callback_on_thread, EM_CALLBACK_THREAD_CONTEXT);
EMSCRIPTEN_RESULT emscripten_websocket_set_onclose_callback_on_thread(
	EMSCRIPTEN_WEBSOCKET_T, void*, emscripten_websocket_close_callback_on_thread, EM_CALLBACK_THREAD_CONTEXT);
EMSCRIPTEN_RESULT emscripten_websocket_send_binary(
	EMSCRIPTEN_WEBSOCKET_T, void* buffer, uint32_t length);
EMSCRIPTEN_RESULT emscripten_websocket_close(
	EMSCRIPTEN_WEBSOCKET_T, unsigned short code, const char* reason);
EMSCRIPTEN_RESULT emscripten_websocket_delete(EMSCRIPTEN_WEBSOCKET_T);
#ifdef __cplusplus
}
#endif

#endif
