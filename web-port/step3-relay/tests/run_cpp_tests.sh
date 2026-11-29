#!/bin/sh
# Build + run the PtWebRelayClient behaviour test (see REPORT.md).
# Uses the real PtWebRelayClient.cpp/.h from the game source and the real
# KSG_EncodeDecode.cpp, with the minimal stubs in tests/stubs standing in
# for <emscripten/*>, <windows.h> and <objbase.h>.
set -e
cd "$(dirname "$0")"
SRC=../../../work/PhongThanSource
g++ -std=c++11 -D__EMSCRIPTEN__ -I stubs -I "$SRC/Sources/MultiServer/Rainbow" \
	test_transport.cpp fake_websocket.cpp \
	"$SRC/Sources/MultiServer/Rainbow/PtWebRelayClient.cpp" \
	"$SRC/Sources/MultiServer/Common/KSG_EncodeDecode.cpp" \
	-o test_transport
./test_transport
