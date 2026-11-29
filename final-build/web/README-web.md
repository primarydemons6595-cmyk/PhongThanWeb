# Vỏ Web Phong Thần — giai đoạn B (JS shell)

Trang + thư viện JS cho bản Phong Thần biên dịch bằng Emscripten.
Contract gốc: `PtWebPresent.h` (bước 2), `PtWebRelayClient.h` (bước 3),
hợp đồng nhật ký truy cập ở `web-port/step5-manifest/tools/README.md` mục 3.

## 1. Cách đóng gói

```
web/
  client.html          <- trang này phục vụ cho người chơi
  client.js            <- Emscripten output (giai đoạn E tạo)
  client.wasm          <- Emscripten output (giai đoạn E tạo)
  ptweb-library.js     <- --js-library khi link (không cần copy riêng khi chạy:
                          nó đã được nhúng vào client.js lúc link)
  data/
    game-manifest.json <- tools bước 5: make_manifest.py
    game-hotlist.json  <- tools bước 5: make_hotlist.py (--seed hoặc từ access log)
    config.ini, package.ini, Ui/, data/*.pak, ...  <- cây loose của client
  tests/               <- harness kiểm chứng Node (không cần khi phát hành)
```

Yêu cầu server tĩnh: **hỗ trợ HTTP Range** (trả `206` + `Accept-Ranges: bytes`)
cho `data/*.pak` — Caddy/nginx mặc định có. Relay WebSocket→TCP (bước 3,
`web-port/step3-relay/proxy/`) phải nghe tại cùng host, đường `/tcp`.

Link (giai đoạn E):

```bash
emcc ... --js-library ptweb-library.js -lwebsocket.js \
     -sEXPORTED_RUNTIME_METHODS=... (theo nhu cầu build)
```

Lưu ý: `ptweb-library.js` đăng ký bằng `addToLibrary({...})` khi có sẵn
(khuôn chuẩn của emsdk 7.0.1 cho user `--js-library`), và tự rơi về
`mergeInto(LibraryManager.library, {...})` với toolchain cũ.

## 2. Chữ ký các hàm `ptw_js_*` đã cài (`ptweb-library.js`)

| Hàm | Chữ ký C tương ứng | Nguồn contract |
|---|---|---|
| `ptw_js_present(buffer, width, height, pitchBytes, format)` | `void ptw_js_present(const void*, int, int, int, int)` | **Đã có trong C++** — `PtWebPresent.h` |
| `ptw_js_relay_url(hostPtr, port, outPtr, outSize)` → `int` | `int ptw_js_relay_url(const char*, unsigned short, char*, int)` | **Đã có trong C++** — `PtWebRelayClient.h` |
| `ptw_js_read_range(pathPtr, offset, dstPtr, length)` → `int` | `int ptw_js_read_range(const char* path, unsigned int offset, void* dst, unsigned int length)` — HTTP Range `bytes=offset-(offset+length-1)` trên `data/<path>`, chép vào heap wasm tại `dst`, trả số byte đã chép (ngắn hơn chỉ ở EOF) hoặc `< 0`. **Chú ý thứ tự: `dst` trước `length`** | **Đã có trong C++** — `PtWebIo.h` (giai đoạn C) |
| `ptw_js_file_size(pathPtr, pSizeOutPtr)` → `int` | `int ptw_js_file_size(const char* path, unsigned int* pSizeOut)` — ghi kích thước thật (u32) vào `HEAPU32[pSizeOut>>2]`, trả `0` khi thành công, `< 0` khi lỗi. Nguồn kích thước: **ưu tiên tra manifest đã nạp** (`window.__ptwManifest`, khớp chính xác rồi tới không phân biệt hoa/thường), fallback probe Range `bytes=0-0` đọc `Content-Range` | **Đã có trong C++** — `PtWebIo.h` (giai đoạn C) |
| `ptw_js_fetch_file(pathPtr)` → `int` | `int ptw_js_fetch_file(const char* path)` — fetch nguyên file `data/<path>`, ghi vào MEMFS tại `/<path>`, trả số byte hoặc `-1` | **MỚI — do vỏ JS định nghĩa** (chưa có khai báo C++ ở đâu; nếu giai đoạn sau viết shim KFile thì dùng đúng chữ ký này) |

Chi tiết hành vi:

- **present**: upload **đồng bộ** trong lúc gọi (đúng contract: buffer chỉ
  hợp lệ trong lời gọi). Texture tạo lại khi size/format đổi; 565 →
  `UNSIGNED_SHORT_5_6_5`/`RGB`, 555 → `UNSIGNED_SHORT_5_5_5_1`/`RGBA`;
  `pitchBytes != width*2` thì JS tự đóng gói lại theo stride (WebGL không có
  row-stride cho các type đóng gói này). Vẽ 1 quad toàn màn hình. Không có
  WebGL → fallback Canvas2D chuyển 565/555 → RGBA `ImageData`. Mọi lỗi đều
  nuốt lặng, **không throw vào C++**. Biến kiểm chứng:
  `window.__ptwFrames` (đếm frame), `window.__ptwLastPresent = {w,h,format,ts}`.
- **relay_url**: sinh `(https: ? wss:// : ws://) + location.host + /tcp?host=
  <encodeURIComponent(host)> &port=<port>`; ghi NUL-terminated vào `out`,
  trả độ dài byte không kể NUL; buffer không đủ / lỗi → `-1` (khớp bản cài
  mẫu trong test bước 3).
- **fetch_file / read_range / file_size**: dùng **XMLHttpRequest đồng bộ**
  (cùng origin) nên phía C++ không cần Asyncify; nếu bản build cuối bật
  Asyncify, chữ ký giữ nguyên vẫn dùng được. Mọi lần gọi đều ghi nhật ký vào
  `window.__ptwAccessLog`: fetch_file và file_size → dòng `path`;
  read_range → dòng `path<TAB>offset<TAB>length` — đúng hợp đồng bước 5 để
  sinh hotlist thật bằng `make_hotlist.py`. read_range có cache trong phiên
  theo `path@offset:length` (tối đa 256 mục); file_size cache kích thước
  theo path. Tiền tố dữ liệu lấy từ `window.__ptwDataBase` (mặc định `data/`,
  `client.html` đặt sẵn).

## 3. `client.html` làm gì

- Canvas `id="screen"` (đồng thời gán `Module.canvas`), `<pre id="log">`,
  dòng trạng thái; `Module.print/printErr` nối vào log + `window.__ptwLog`;
  `onRuntimeInitialized` báo trạng thái + bắt đầu đồng bộ userdata định kỳ.
- **Tiền nạp (preRun + `addRunDependency('ptw-preload')`)**: (1) nạp lại
  userdata từ IndexedDB vào MEMFS; (2) fetch `data/game-manifest.json` rồi
  `data/game-hotlist.json`, nạp vào MEMFS tại `/` các file: `config.ini`,
  `package.ini` (nếu có trong manifest) + các mục hotlist **loại 1** (nguyên
  file), rút gọn tối đa 200 file. Thiếu file/manifest/hotlist → log cảnh báo,
  không chặn game (game vẫn nạp theo yêu cầu qua `ptw_js_fetch_file`).
- **Userdata**: quét MEMFS các đường `/config.ini` (ở gốc, không phân biệt
  hoa/thường) và cây `/UserData/**`, ghi xuống IndexedDB
  `phongthan-web-userdata` (store `files`) — định kỳ 15 s, khi tab ẩn, khi
  `beforeunload`, và nút bấm thủ công.
- **Input (kênh tạm)**: chuột trên canvas + phím trên window + một `<input>`
  ẩn cho text/IME đều đẩy sự kiện `{type, x, y, button, key, code, text}`
  vào `window.__ptwInputQueue` — hàng đợi này **chờ phía C++ (shim input ở
  giai đoạn sau) tiêu thụ**; Emscripten HTML5 API mặc định không bị vỏ này
  can thiệp. Có nút toàn màn hình + chọn tỉ lệ khung hiển thị.

## 4. Đối chiếu WebSocket API — emsdk 7.0.1 thật vs `CPtWebRelayClient`

Nguồn đối chiếu: `~/workspace/tools/emsdk/upstream/emscripten/system/include/
emscripten/websocket.h` + `src/lib/libwebsocket.js` (emcc 7.0.1) so với
`PtWebRelayClient.cpp/.h` và stub tự viết ở bước 3
(`web-port/step3-relay/tests/stubs/emscripten/websocket.h`).

| Hàm C++ đang dùng | emsdk 7.0.1 thật | Kết luận |
|---|---|---|
| `emscripten_websocket_new(szUrl, NULL)` (2 tham số: url, protocols) | `EMSCRIPTEN_WEBSOCKET_T emscripten_websocket_new(EmscriptenWebSocketCreateAttributes*)` — **1 tham số struct** `{url, protocols, createOnMainThread}`, khởi tạo bằng macro `emscripten_websocket_init_create_attributes()` | ❌ **LỆCH — không biên dịch được.** Stub bước 3 là API đời cũ. Giai đoạn tích hợp phải sửa C++: điền struct rồi gọi `new(&attrs)` |
| `emscripten_websocket_set_onopen/onmessage/onerror/onclose_callback_on_thread(socket, this, &Cb, EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD)` | Cùng chữ ký `(socket, userData, callback, pthread_t targetThread)`, trả `EMSCRIPTEN_RESULT`; hằng `EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD` có thật (`html5.h:427`, `((pthread_t)0x1)`); kiểu callback `bool (*)(int, const Event*, void*)` và `EM_BOOL` ở 7.0.1 là `#define EM_BOOL bool` (`em_types.h:35`) nên các static callback khai `EM_BOOL` khớp | ✅ Khớp về chữ ký |
| — nhưng `OnWsMessage` đọc `pEvent->isBinary` | `EmscriptenWebSocketMessageEvent` thật = `{socket; uint8_t* data; uint32_t numBytes; bool isText}` — **không có trường `isBinary`** (stub bước 3 tự chế `void* data` + `isBinary`) | ❌ **LỆCH — không biên dịch được.** Phải sửa C++: `if (pEvent->isText) return EM_TRUE;` (ngược nghĩa với `!isBinary`). `data` thật là `uint8_t*` — chỗ cast sẵn có trong code xử lý được |
| `emscripten_websocket_send_binary(socket, ptr, (uint32_t)len)` → `EMSCRIPTEN_RESULT` | Giống hệt | ✅ Khớp |
| `emscripten_websocket_close(socket, 1000, "…")` | `close(EMSCRIPTEN_WEBSOCKET_T, unsigned short, const char*)` — giống hệt | ✅ Khớp |
| `emscripten_websocket_delete(socket)` | Giống hệt | ✅ Khớp |

Ghi chú thêm: `EmscriptenWebSocketCloseEvent` thật có thứ tự trường
`{socket, wasClean, code, reason[512]}` khác stub `{socket, code, reason,
wasClean}` — code C++ hiện **không đọc trường nào** của sự kiện close/error/
open nên không ảnh hưởng. Link cần cờ **`-lwebsocket.js`** (thư viện thật là
`src/lib/libwebsocket.js`).

## 5. Kiểm chứng đã chạy (Node, trong `tests/`)

```bash
node --check ptweb-library.js        # đạt (file parse độc lập được)
node tests/verify-library.js         # 29/29 PASS
node tests/verify-present-2d.js      # PASS (fallback 2D: 565→RGBA đúng,
                                     #  stride theo pitch bỏ qua padding)
```

`verify-library.js` nạp `ptweb-library.js` với stub `addToLibrary`/
`mergeInto` + `UTF8ToString/stringToUTF8/lengthBytesUTF8` + `HEAPU8/HEAPU32`
+ `FS` + XHR đồng bộ giả (có Range/206 + Content-Range), gọi thật cả 5 hàm:
relay_url sinh đúng `wss://…/tcp?host=…&port=5622` và `-1` khi buffer nhỏ;
fetch_file ghi đúng vào MEMFS + ghi log; read_range chép đúng trang 16 KB
vào heap + log dạng TAB + trả ngắn ở EOF; file_size ghi đúng u32 kích thước
qua `Content-Range` và ưu tiên manifest (kể cả file chỉ có trong manifest,
khớp không phân biệt hoa/thường); present không throw khi không có DOM và cập nhật
`__ptwFrames/__ptwLastPresent`. Phần JS inline của `client.html` được trích
ra và parse bằng `vm.Script` trong cùng harness.
