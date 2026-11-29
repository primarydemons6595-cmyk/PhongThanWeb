# Báo cáo giai đoạn B — Vỏ JS cho bản Web Phong Thần (Emscripten)

Ngày: 2026-11-29. Phạm vi: **chỉ tạo file mới** trong
`web-port/final-build/web/`, không sửa source C++ nào.
Đã gồm cả **bổ sung từ giai đoạn C**: `ptw_js_file_size` + chữ ký chốt của
`ptw_js_read_range` trong `Sources/Engine/Src/PtWebIo.h` (đọc trực tiếp file
đó và `XPackFile.cpp` để cài đúng, thay cho suy đoán ban đầu).

## 1. File đã tạo

| File | Vai trò |
|---|---|
| `web/ptweb-library.js` | File `--js-library`: cài 5 import `ptw_js_*` (mục 2) |
| `web/client.html` | Trang vỏ: canvas/log/trạng thái, tiền nạp MEMFS, userdata IndexedDB, hàng đợi input |
| `web/README-web.md` | Cách đóng gói, bảng chữ ký, đối chiếu WebSocket API, kiểm chứng |
| `web/tests/verify-library.js` | Harness Node: stub môi trường Emscripten, gọi thật 5 hàm + parse JS inline của client.html |
| `web/tests/verify-present-2d.js` | Harness Node riêng cho fallback Canvas2D của present (canvas giả) |

## 2. Chữ ký chính xác đã cài (trong `ptweb-library.js`)

| Hàm JS | Chữ ký C | Nguồn contract |
|---|---|---|
| `ptw_js_present(buffer, width, height, pitchBytes, format)` | `void ptw_js_present(const void* buffer, int width, int height, int pitchBytes, int format)` | `PtWebPresent.h` (bước 2) |
| `ptw_js_relay_url(hostPtr, port, outPtr, outSize) → int` | `int ptw_js_relay_url(const char* host, unsigned short port, char* outUrl, int outUrlSize)` | `PtWebRelayClient.h` (bước 3) |
| `ptw_js_read_range(pathPtr, offset, dstPtr, length) → int` | `int ptw_js_read_range(const char* path, unsigned int offset, void* dst, unsigned int length)` | **`PtWebIo.h` (giai đoạn C)** |
| `ptw_js_file_size(pathPtr, pSizeOutPtr) → int` | `int ptw_js_file_size(const char* path, unsigned int* pSizeOut)` | **`PtWebIo.h` (giai đoạn C)** |
| `ptw_js_fetch_file(pathPtr) → int` | `int ptw_js_fetch_file(const char* path)` | **Vỏ JS tự định nghĩa** — grep toàn source: chưa có khai báo C++ nào cho hàm này (chỉ được nhắc tên trong comment của `PtWebPresent.h`/`PtWebIo.h`) |

Hành vi chính:

- **present**: upload đồng bộ trong lúc gọi (buffer chỉ hợp lệ trong lời
  gọi); texture tạo lại khi size/format đổi; 565 → `UNSIGNED_SHORT_5_6_5`/
  `RGB`, 555 → `UNSIGNED_SHORT_5_5_5_1`/`RGBA`; `pitchBytes != width*2` thì
  đóng gói lại theo stride (WebGL không có row-stride cho packed type); vẽ 1
  quad; fallback Canvas2D (565/555 → RGBA `ImageData`) khi không có WebGL;
  mọi lỗi nuốt lặng, không throw vào C++. Biến kiểm chứng:
  `window.__ptwFrames`, `window.__ptwLastPresent = {w, h, format, ts}`.
- **relay_url**: `(https: ? wss:// : ws://) + location.host + /tcp?host=
  <encodeURIComponent(host)>&port=<port>`; ghi NUL-terminated vào `out`,
  trả độ dài byte không kể NUL; buffer nhỏ/lỗi → `-1` (khớp bản cài mẫu
  trong test bước 3: `test_transport.cpp:16-22`).
- **read_range** (đúng contract `PtWebIo.h`, **thứ tự tham số: dst trước
  length**): đồng bộ; HTTP Range `bytes=offset-(offset+length-1)` trên
  `data/<path>`; chép vào `HEAPU8` tại `dst`; trả số byte đã ghi (ngắn chỉ
  khi cuối file), `< 0` khi lỗi; log `path<TAB>offset<TAB>length` vào
  `window.__ptwAccessLog`. Cache trong phiên theo `path@offset:length`
  (≤256 mục). C++ chỉ gọi trang canh biên 16384/length 16384 nhưng hàm cài
  đúng cho mọi length.
- **file_size** (bổ sung giai đoạn C): đồng bộ; ghi u32 kích thước thật vào
  `HEAPU32[pSizeOut>>2]`; trả `0` thành công, `< 0` lỗi. **Nguồn kích thước
  ưu tiên manifest đã nạp** (`window.__ptwManifest` do client.html fetch —
  định dạng bước 5 `[path, size, version]`; khớp chính xác, rồi khớp không
  phân biệt hoa/thường), fallback probe Range `bytes=0-0` đọc
  `Content-Range` (hoặc độ dài body nếu server trả 200). Log dòng `path`
  trần (dạng "file opened" theo contract). Thiếu hàm này = undefined symbol
  khi link vì `XPackFile::WebOpen` gọi nó.
- **fetch_file**: fetch nguyên file `data/<path>` (XHR đồng bộ), ghi vào
  MEMFS tại `/<path>` (tự tạo thư mục cha), trả số byte hoặc `-1`; log dòng
  `path` trần.
- Cả fetch_file/read_range đều dùng **XHR đồng bộ** (đúng yêu cầu "đồng bộ"
  của `PtWebIo.h` — C++ đọc buffer ngay lệnh kế tiếp), nên không cần
  Asyncify; nếu build cuối bật Asyncify, chữ ký giữ nguyên.
- Đăng ký thư viện: dùng `addToLibrary({...})` khi có sẵn (khuôn chuẩn
  emsdk 7.0.1 cho user `--js-library` — `mergeInto` ở 7.0.1 chỉ còn là hàm
  nội bộ của toolchain, `src/modules.mjs:539`), rơi về
  `mergeInto(LibraryManager.library, {...})` với toolchain cũ/harness test.

## 3. `client.html`

- Canvas `id="screen"` (gán `Module.canvas`), `<pre id="log">`, trạng thái;
  `Module.print/printErr` → log + `window.__ptwLog`; `onRuntimeInitialized`
  → cập nhật trạng thái + bắt đầu đồng bộ userdata định kỳ 15 s.
- Tiền nạp trong `preRun` + `addRunDependency('ptw-preload')`: (1) nạp lại
  userdata từ IndexedDB vào MEMFS; (2) fetch `data/game-manifest.json` (lưu
  `window.__ptwManifest` — cũng là nguồn cho `ptw_js_file_size`) và
  `data/game-hotlist.json`, nạp vào MEMFS tại `/`: `config.ini`,
  `package.ini` (nếu có trong manifest) + mục hotlist **loại 1**, rút gọn
  tối đa 200 file. Mọi lỗi (thiếu manifest/hotlist/file) chỉ log cảnh báo,
  không chặn main.
- Userdata: quét MEMFS `/config.ini` (gốc, không phân biệt hoa/thường) +
  cây `/UserData/**` → IndexedDB `phongthan-web-userdata` (store `files`);
  đồng bộ định kỳ, khi tab ẩn, `beforeunload`, nút thủ công.
- Input: chuột (mousedown/up/move, tọa độ đã scale về độ phân giải canvas),
  phím (keydown/keyup trên window), `<input>` ẩn cho text/IME → đẩy
  `{type, x, y, button, key, code, text}` vào `window.__ptwInputQueue`.
  **Đây là hàng đợi tạm chờ shim input phía C++ tiêu thụ** (giai đoạn sau);
  Emscripten HTML5 API mặc định không bị can thiệp. Có nút fullscreen +
  chọn tỉ lệ khung hiển thị.

## 4. Đối chiếu WebSocket API emsdk 7.0.1 (kết luận: LỆCH ở 2 điểm, đều chặn biên dịch)

Nguồn: `~/workspace/tools/emsdk/upstream/emscripten/system/include/
emscripten/websocket.h` + `src/lib/libwebsocket.js` (emcc 7.0.1), đối chiếu
`PtWebRelayClient.cpp/.h` và stub tự viết của bước 3
(`step3-relay/tests/stubs/emscripten/websocket.h`):

| Điểm | C++ đang dùng (theo stub đời cũ) | 7.0.1 thật | Kết luận |
|---|---|---|---|
| `emscripten_websocket_new` | `new(szUrl, NULL)` — 2 tham số (url, protocols) | `new(EmscriptenWebSocketCreateAttributes*)` — 1 tham số struct `{url, protocols, createOnMainThread}`, khởi tạo bằng `emscripten_websocket_init_create_attributes()` | ❌ **LỆCH** — giai đoạn tích hợp phải sửa C++ (điền struct) |
| `set_onopen/onmessage/onerror/onclose_callback_on_thread` | `(socket, userData, callback, EM_CALLBACK_THREAD_CONTEXT_MAIN_RUNTIME_THREAD)`, callback trả `EM_BOOL` | Chữ ký giống hệt; hằng có thật ở `html5.h:427` (`((pthread_t)0x1)`); kiểu callback thật `bool (*)(...)` và `EM_BOOL` là `#define EM_BOOL bool` (`em_types.h:35`) | ✅ Khớp |
| Trường sự kiện message mà `OnWsMessage` đọc | `pEvent->isBinary`, `data` là `void*` | Struct thật: `{socket; uint8_t* data; uint32_t numBytes; bool isText}` — **không có `isBinary`** | ❌ **LỆCH** — phải sửa C++ thành `if (pEvent->isText) return EM_TRUE;` (ngược nghĩa `!isBinary`); `data` là `uint8_t*`, chỗ cast sẵn có xử lý được |
| `emscripten_websocket_send_binary(socket, ptr, uint32_t)` | — | Giống hệt, trả `EMSCRIPTEN_RESULT` | ✅ Khớp |
| `emscripten_websocket_close(socket, 1000, "…")` | — | `close(socket, unsigned short, const char*)` giống hệt | ✅ Khớp |
| `emscripten_websocket_delete(socket)` | — | Giống hệt | ✅ Khớp |

Ghi chú: `EmscriptenWebSocketCloseEvent` thật có thứ tự trường
`{socket, wasClean, code, reason[512]}` khác stub — không ảnh hưởng vì C++
không đọc trường nào của sự kiện close/error/open. Link cần `-lwebsocket.js`.

## 5. Kiểm chứng đã chạy (số liệu thật)

```bash
node --check ptweb-library.js     # OK — file parse độc lập được
node tests/verify-library.js      # TOTAL 29/29 passed
node tests/verify-present-2d.js   # PASS
```

- `verify-library.js` (29 ca): đăng ký thư viện qua stub
  `addToLibrary`/`mergeInto`; relay_url sinh đúng
  `wss://choi.example.fun/tcp?host=125.253.114.252&port=5622`, trả đúng độ
  dài byte, `-1` khi buffer nhỏ, `ws://` khi trang http; fetch_file ghi đúng
  nội dung vào MEMFS `/config.ini` + log; read_range (thứ tự mới) chép đúng
  trang 16 KB vào heap + log dạng TAB + trả 10 byte ở EOF + `-1` khi 404;
  file_size ghi đúng u32 40000 qua Content-Range, **ưu tiên manifest** (file
  chỉ có trong manifest vẫn ra đúng 777777, khớp không phân biệt hoa/thường
  ra 1234), `-1` khi 404; present không throw khi không có DOM + cập nhật
  `__ptwFrames/__ptwLastPresent`; JS inline của client.html trích ra parse
  bằng `vm.Script` đạt + có đủ canvas/log/manifest/hotlist/IndexedDB/
  input queue.
- `verify-present-2d.js`: canvas giả (WebGL null) → fallback 2D chuyển
  565→RGBA đúng (đỏ `255,0,0,255`, xanh lá `0,255,0,255`) và **tôn trọng
  pitch** (bỏ qua 2 pixel padding).
- Chưa kiểm chứng được ở giai đoạn này: đường WebGL thật của present và
  toàn bộ client.html trong trình duyệt thật — cần bản `client.js` của
  giai đoạn E + chạy thử trong browser.

## 6. Điều giai đoạn E cần biết khi link

- Link: `emcc ... --js-library web/ptweb-library.js -lwebsocket.js`
  (`-lwebsocket.js` bắt buộc cho `CPtWebRelayClient`).
- `ptweb-library.js` dùng các runtime: `UTF8ToString`, `stringToUTF8`,
  `lengthBytesUTF8`, `FS`, `HEAPU8`, `HEAPU32` (đã khai `__deps` tương ứng);
  nếu build với `-sSTRICT`/`MINIMAL_RUNTIME` cần kiểm tra các symbol này có
  mặt.
- Biến window dùng cho kiểm chứng tự động: `__ptwFrames`,
  `__ptwLastPresent`, `__ptwAccessLog` (mảng dòng theo hợp đồng bước 5 —
  xuất ra file rồi chạy `make_hotlist.py` là có hotlist thật),
  `__ptwLog`, `__ptwInputQueue`, `__ptwManifest`, `__ptwStatus`,
  `__ptwDataBase` (mặc định `data/`).
- Đóng gói: `client.html` + `client.js` + `client.wasm` cùng thư mục;
  `data/` chứa cây loose + `game-manifest.json` + `game-hotlist.json`;
  server tĩnh phải hỗ trợ Range (206) cho `data/*.pak`; relay `/tcp` cùng
  host (proxy bước 3).
- Hai lỗi chặn biên dịch phía C++ cần sửa ở giai đoạn tích hợp (mục 4):
  `emscripten_websocket_new` (struct attributes) và `pEvent->isBinary` →
  `!pEvent->isText`. Giai đoạn B không sửa C++ theo đúng phạm vi.
- XHR đồng bộ bị trình duyệt cảnh báo deprecated trên main thread nhưng vẫn
  chạy; đây là lựa chọn có chủ ý theo contract đồng bộ của `PtWebIo.h`
  (phương án thay thế là cache trang do shell prefetch + Asyncify — đổi ở
  giai đoạn sau nếu cần, chữ ký không đổi).
