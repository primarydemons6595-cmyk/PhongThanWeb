// Test hooks into the fake WebSocket implementation (fake_websocket.cpp).
#ifndef PT_TEST_FAKE_WEBSOCKET_H
#define PT_TEST_FAKE_WEBSOCKET_H
#include <string>
#include <vector>

int fake_ws_last_handle();
std::string fake_ws_url(int handle);
void fake_ws_open(int handle);
void fake_ws_message(int handle, const void* data, size_t length, bool isBinary = true);
void fake_ws_close_event(int handle);
std::vector<unsigned char> fake_ws_sent(int handle);	// concatenated bytes
int fake_ws_sent_message_count(int handle);
bool fake_ws_is_closed(int handle);
void fake_set_now_ms(double ms);

#endif
