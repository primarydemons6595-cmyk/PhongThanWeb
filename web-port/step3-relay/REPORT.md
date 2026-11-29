# Báo cáo step3-relay — Transport WebSocket cho Rainbow + proxy WebSocket→TCP (bước 3 port Web/Emscripten)

Ngày: 2026-11-28. Source: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Sao lưu: `web-port/step3-relay/backup/` — **trống có chủ ý** (xem README trong đó): bước này **không sửa file gốc nào**, transport là 2 file mới, toàn bộ nội dung nằm trong `#if defined(__EMSCRIPTEN__)`.
Không commit, không push. Không làm: JS glue hoàn chỉnh, factory/LoadLibrary (bước 4), KWin32 stub, manifest (bước 5).

## File đã tạo

| File | Vai trò |
|---|---|
| `Sources/MultiServer/Rainbow/PtWebRelayClient.h` | Khai báo `CPtWebRelayClient : public IClient` + contract JS `ptw_js_relay_url` (bản gốc của contract nằm trong comment đầu file này) |
| `Sources/MultiServer/Rainbow/PtWebRelayClient.cpp` | Cài đặt transport (~430 dòng, guard `__EMSCRIPTEN__` toàn file) |
| `web-port/step3-relay/proxy/relay-proxy.js` | Proxy WebSocket→TCP, Node thuần thư viện chuẩn, tự cài đặt RFC 6455 tối thiểu |
| `web-port/step3-relay/proxy/README.md` | Cấu hình proxy, mẫu Caddy, biến môi trường |
| `web-port/step3-relay/tests/` | Test proxy (Python stdlib) + test transport C++ (g++ + stub + KSG thật) |

## 1. Đọc thật — kiến trúc gốc nằm ở đâu

- `IClient` (`Headers/IClient.h:25-82`): 7 hàm `Startup, Cleanup, ConnectTo, RegisterMsgFilter, SendPackToServer, GetPackFromServer, Shutdown` + `IUnknown`, cộng `IClientFactory` (`SetEnvironment, CreateClientInterface`) và hàm tự do `CreateInterface`.
- Phía dùng: `Sources/GameClient/NetConnect/NetConnectAgent.cpp` — `:75-81` nạp `Rainbow.dll` bằng `LoadLibrary`/`GetProcAddress("CreateInterface")` (nhánh offline ở `:68` dùng `PtEmbedded_CreateClientFactory()`); `:129` `CreateClientInterface(IID_IESClient)`, `:134` `Startup()`, `:137` `RegisterMsgFilter(..., ClientCallBack)`, `:145`/`:207` `ConnectTo()` cho gateway (5622) và game server (6666) — **hai đối tượng IClient độc lập**; `Breathe()` gọi `GetPackFromServer` vòng lặp tại `:328` (gateway) và `:391` (world). Hai kết nối độc lập này map thẳng sang hai WebSocket độc lập, không cần multiplex.
- Cài đặt gốc: `CGameClient` (`Sources/MultiServer/Rainbow/ClientStage.h:27`) **kế thừa** `CSocketClient` (Win32, thread + event select) — giá trị của nó không nằm ở socket mà ở 3 lớp protocol phía trên socket (mục 2). Vì vậy bước này **không vá `CGameClient`/`CSocketClient`** (vá nghĩa là kéo cả đống Win32 thread/IOBuffer vào web), mà viết một `IClient` mới cài lại đúng 3 lớp đó trên một byte stream khác — cùng khuôn với `CPtVirtualClient` của bản offline vốn cũng là một `IClient` tự cài đặt (PtEmbeddedTransport).

## 2. Cipher header và mã hoá nằm ở lớp nào (bằng chứng)

Relay chỉ chở byte thô vì toàn bộ bảo mật nằm **phía trên** transport, end-to-end giữa client và server game:

1. **Cipher header (bắt tay khoá)** — nằm trong `CSocketClient::WaitAndVerifyCipher()`, `Sources/MultiServer/Common/SocketClient.cpp:556-649`, được gọi đồng bộ ngay trong `StartConnections()` (`SocketClient.cpp:93`):
   - `recv()` đúng `sizeof(m_theSendAccountBegin)` = `sizeof(WORD) + sizeof(ACCOUNT_BEGIN)` = **34 byte** (`SocketClient.cpp:592`), có thể qua nhiều lần recv (cộng dồn `dwTotalLength`).
   - Kiểm tra `ProtocolType == CIPHER_PROTOCOL_TYPE` (`0x20`, `Sources/MultiServer/Common/Cipher.h`) tại `:614`; `Mode != 0` thì đóng socket (`:616-633`).
   - Đặt khoá: `m_uServerKey = ~(pAccountBegin->ServerKey)`, `m_uClientKey = ~(pAccountBegin->ClientKey)` (`:638-639`; khai báo khoá ở `SocketClient.h:82-83`).
   - Đây chính là thứ FS Seaweed log là `[rainbow-web] no cipher header / bad cipher header` — bản của họ cũng tái hiện bước kiểm tra này phía client.
2. **Mã hoá payload (KSG)** — nằm trong `CGameClient`, không nằm trong socket:
   - Gửi: `Sources/MultiServer/Rainbow/PhongThanClientSend.inl:25-29` — ghi `WORD frameSize` rồi `KSG_EncodeBuf(datalength, buf+2, &m_uClientKey)`.
   - Nhận: `ClientStage.cpp:249-252` (`ProcessCommand`) — `KSG_DecodeBuf(used-2, buf+2, &m_uServerKey)`.
   - Cả hai đi qua wrapper ở `Sources/MultiServer/Common/KSG_EncodeDecode.h:19,30` — wrapper chép khoá ra biến cục bộ rồi mới gọi, nên trạng thái khoá lăn (rolling) **không** được lưu lại sau mỗi gói. Transport mới gọi đúng các wrapper này nên hành vi được kế thừa nguyên vẹn, không cần (và không được) "sửa".
3. **Framing** — `WORD` đầu mỗi gói là **tổng** độ dài gói kể cả 2 byte của nó: nhận ở `ClientStage.cpp:268-275` (`GetMessageSize`) + `ProcessDataStream` (`:278+`); byte TCP đến rời rạc được cộng dồn vào `m_pRecvBuffer` ở `ReadCompleted` (`:365+`).

## 3. Thiết kế transport mới

**Lựa chọn công nghệ:** dùng API WebSocket chính thức của Emscripten (`<emscripten/websocket.h>`, link `-lwebsocket.js`) thay vì tự định nghĩa một bộ `ptw_js_*` cho từng thao tác. Lý do: ít phụ thuộc tự chế nhất — API này do upstream duy trì, chạy callback trên main thread, và chỉ còn **một** import JS tự chế duy nhất là `ptw_js_relay_url(host, port, out, outSize)` (JS sinh URL `wss://<host-trang>/tcp?host=&port=` từ `location`, C++ không biết domain mình đang chạy). Khuôn này giống hệt bước 2 (một import `ptw_js_present`). JS glue thật cho import này thuộc bước vỏ web, bước này chỉ chốt contract trong `PtWebRelayClient.h`.

**Ánh xạ từng hàm IClient → WebSocket:**

| IClient | Gốc (Win32) | Bản web (`CPtWebRelayClient`) |
|---|---|---|
| `Startup()` | `CSocketClient::Start()` — sinh thread mạng | Không làm gì, trả `S_OK` (callback WS chạy trên main thread) |
| `ConnectTo(host, port)` | `Connect()` + `StartConnections()`: tạo socket, **chặn** chờ `WaitAndVerifyCipher()` xong mới trả `S_OK` | `ptw_js_relay_url` → `emscripten_websocket_new(url)` + đăng ký 4 callback; trả `S_OK` ngay (không chặn được trên main thread trình duyệt). Trạng thái: `Connecting → AwaitCipher → Connected` |
| `RegisterMsgFilter(p, cb)` | Lưu callback; thread gọi `enumServerConnectCreate` khi FD_CONNECT, `enumServerConnectClose` khi dừng | Lưu y hệt; `Create` bắn khi **cipher header kiểm tra xong** (không phải khi WS open), `Close` bắn đúng 1 lần khi lỗi/đóng/timeout |
| `SendPackToServer(p, n)` | Validate (n ≤ 65533, gói ≤ capacity) → WORD framing → `KSG_EncodeBuf` → `Write()` (`.inl:1-29`) | Validate y hệt (capacity = tham số constructor, factory gốc truyền 512 KiB qua `SetEnvironment`). Đã `Connected`: framing + encode + `emscripten_websocket_send_binary`. Chưa xong cipher: **xếp hàng payload chưa mã hoá** theo FIFO, cipher xong thì encode+gửi lần lượt — giữ đúng bất biến "cipher state và thứ tự ghi là một thao tác" của `.inl:17` |
| `GetPackFromServer(len)` | `ProcessDataStream`: đủ 1 frame WORD mới `ProcessCommand` (decode KSG), trả payload của đúng 1 gói, chưa đủ thì rỗng | Y hệt trên buffer stream nội bộ: thiếu byte → `NULL, len=0`; đủ frame → copy ra buffer đọc riêng, `KSG_DecodeBuf`, trả 1 gói/lần gọi. Frame hỏng (WORD < 3 hoặc vượt capacity) → đóng kết nối, như bản gốc đóng khi "Too much data!" |
| `Shutdown()` | `StopConnections()` → `OnStopConnections` bắn `Close` | `emscripten_websocket_close` + `delete`, bắn `Close` nếu đang active |
| `Cleanup()` | `StopConnections` + chờ thread tắt | Đóng/xoá socket, xoá buffer, không bắn event (giống gốc: Cleanup không qua OnStopConnections) |
| `QueryInterface/AddRef/Release` | COM, `InterlockedIncrement/Decrement` | Y hệt về ngữ nghĩa; đếm ref bằng `++/--` thường (web đơn luồng) |

**Xử lý stream ↔ message:** WebSocket là message, TCP là stream — transport giữ một buffer byte tuyến tính: mọi message binary đến được **nối vào đuôi** (`HandleBytes`), phía đọc tiêu thụ từ đầu theo đúng ngữ nghĩa stream: cipher header cần 34 byte (message bị chia nhỏ thì chờ đủ), frame WORD bị chia giữa chừng thì giữ lại chờ message sau, nhiều frame gộp trong một message thì `GetPackFromServer` trả từng gói một theo thứ tự. Message text (không phải binary) bị bỏ qua — relay đúng chuẩn không bao giờ gửi text. Gửi đi: mỗi gói game = đúng một message binary (không bắt buộc, chỉ là lựa chọn đơn giản; phía proxy ghi xuống TCP theo thứ tự tới nên ranh giới message không có ý nghĩa ở tầng TCP).

**Điểm lệch ngữ nghĩa đã chủ động ghi vào header (không giấu):**
1. `ConnectTo` không chặn: caller thấy `S_OK` nghĩa là "đã bắt đầu nối", thành công thật báo qua callback `Create`, thất bại qua `Close`. `NetConnectAgent` hiện đặt `m_bIsClientConnecting = true` ngay khi `ConnectTo` trả `S_OK` và dựa vào `Breathe()`/timeout riêng (`m_uClientTimeoutLimit`) để xử lý chết kết nối — tương thích với mô hình này, nhưng đây vẫn là điểm bước 4 phải đối chiếu khi nối factory.
2. Timeout cipher: gốc chờ tối đa 1000 giây (`g_dwTimeout`, SocketClient.cpp:554) — bản web đặt 30 giây, kiểm tra cơ hội (opportunistic) trong `SendPackToServer`/`GetPackFromServer` vì không có thread/timer riêng; `Breathe()` gọi hai hàm này mỗi frame nên độ trễ phát hiện ≤ 1 frame khi game đang chạy.

## 4. Proxy phía server

`proxy/relay-proxy.js` — Node.js **chỉ dùng thư viện chuẩn** (`http`, `net`, `crypto`), tự cài đặt RFC 6455 tối thiểu: bắt tay (SHA-1 + GUID), giải mã frame client (bắt buộc masked, hỗ trợ độ dài 16/64-bit, **ghép frame bị phân mảnh**), ping→pong, close. Dữ liệu WS→TCP ghi nguyên byte theo thứ tự; dữ liệu TCP→WS đóng thành frame binary theo từng chunk tới.

Chống open proxy (bắt buộc, đã test):
- `host` trong query **phải bằng đúng** `PT_RELAY_TARGET_HOST` cấu hình; khác → HTTP 403 **trước** khi bắt tay WS hoàn tất.
- `port` phải thuộc `PT_RELAY_PORTS` (mặc định `5622,6666`); ngoài → 403.
- Giới hạn cơ bản: message tối đa 2 MiB (`PT_RELAY_MAX_MESSAGE`), 200 kết nối (`PT_RELAY_MAX_CONN`), 5 MiB/s mỗi kết nối (`PT_RELAY_RATE_BPS`), idle timeout 120 s (`PT_RELAY_IDLE_MS`); log mọi connect/reject/close kèm timestamp.
- Sản xuất đặt sau Caddy kết thúc TLS (mẫu Caddyfile trong `proxy/README.md`) — đúng bố cục FS Seaweed (Caddy + serve.mjs): trình duyệt nói `wss://` tới Caddy, Caddy chuyển `/tcp` về proxy nghe ở localhost.

## 5. Kiểm chứng thật

### 5a. Proxy (`tests/test_proxy.py` — Python stdlib: WS client viết tay + TCP echo server giả lập Bishop trên 5622 và 6666, echo trả ngược theo chunk 7 byte)

Lệnh: `python3 tests/test_proxy.py` — **8/8 đạt**:

| Ca | Kết quả |
|---|---|
| a1: 1 message 1000 B, echo trả theo frame 7 B | Byte khớp 1000/1000 |
| a2: message 5000 B bị **phân mảnh WS** (FIN=0 + continuation) | Ghép lại khớp 5000/5000 |
| a3: 256 message 1 byte liên tiếp | Thứ tự + nội dung khớp |
| a4: 3 frame **gộp trong 1 segment TCP** (111+2222+333 B) | Khớp 2666/2666 |
| a5: 200.000 B theo message 16 KiB | Khớp 200.000/200.000 |
| b: `port=5001` (ngoài whitelist) | Bị từ chối, HTTP 403 |
| c: `host=10.0.0.99` (host lạ) | Bị từ chối, HTTP 403 |
| c2: `host=localhost` (không khớp chính xác cấu hình) | Bị từ chối, HTTP 403 |

### 5b. Transport C++ (`tests/run_cpp_tests.sh` — g++ `-D__EMSCRIPTEN__`, stub tối thiểu tự viết cho `<emscripten/websocket.h>`, `<windows.h>`, `<objbase.h>`; dùng **KSG_EncodeDecode.cpp thật** của source và header `IClient.h`/`Cipher.h` thật)

Lệnh: `sh tests/run_cpp_tests.sh` — **27/27 đạt**, gồm: URL relay sinh đúng qua `ptw_js_relay_url`; gửi trước cipher bị xếp hàng và **không** có byte nào ra wire; cipher header bị chia 2 message → chưa đủ thì chưa bắn `Create`; đủ header → bắn `Create` đúng 1 lần và gói xếp hàng được flush, giải mã ngược bằng khoá client ra đúng payload gốc; frame đến bị chia 3 message → `GetPack` rỗng cho tới khi đủ, rồi trả nguyên gói đã decode; 2 frame gộp 1 message → trả theo thứ tự, mỗi lần 1 gói; payload vượt capacity bị `E_FAIL`; server đóng → `Close` đúng 1 lần; header sai `ProtocolType` → `Close`, không `Create`; `Mode != 0` → `Close`; timeout cipher 30 s → `Close` phát hiện từ lần poll `GetPack`; `QueryInterface` đúng/sai IID.

### 5c. Nhánh Win32 không đổi

- `git status` trong cây source: bước 3 chỉ thêm 2 file `??` mới (`PtWebRelayClient.h/.cpp`); file `M` duy nhất trong vùng MultiServer là `KSG_EncodeDecode.cpp` của **bước 1**. Không file gốc nào bị đụng.
- Đếm tiền xử lý: `.h` `#if`-họ 4 / `#endif` 4; `.cpp` 1 / 1 — cân bằng.
- Biên dịch header ở cả 2 chế độ với stub: không định nghĩa `__EMSCRIPTEN__` → tiền xử lý cho ra **0** lần xuất hiện của `CPtWebRelayClient` (file rỗng với build Win32) và biên dịch qua; có `__EMSCRIPTEN__` → biên dịch qua.

## 6. Chưa làm được / rủi ro

- **Chưa nối vào game:** factory vẫn qua `LoadLibrary` (NetConnectAgent.cpp:75) — bước 4 phải cho factory trả `CPtWebRelayClient` ở nhánh web (khuôn đã có sẵn: nhánh embedded ở `:68`). Chưa có JS glue thật cho `ptw_js_relay_url` (chỉ có contract + bản cài đặt mẫu trong test).
- **Chưa biên dịch bằng emsdk thật:** test dùng stub tự viết mô phỏng `<emscripten/websocket.h>`. Chữ ký API WebSocket của Emscripten đã thay đổi giữa các thế hệ (bản mới chuyển dần sang `emscripten_websocket_create` với struct thuộc tính) — khi chốt phiên bản emsdk ở bước build thật phải đối chiếu lại 6 hàm đã dùng (`new`, 4 hàm `set_on*_callback_on_thread`, `send_binary`, `close`, `delete`) và tuỳ chọn `-lwebsocket.js`.
- **Độ trễ:** thêm 1 hop WS + proxy so với TCP trực tiếp; mỗi gói game thành 1 frame WS (overhead 2-14 byte/frame phía server→client, client→server do trình duyệt tự mask). Với gói nhỏ kiểu game này là không đáng kể so với RTT mạng, nhưng chưa đo trên đường thật.
- **Thứ tự message:** WebSocket trên một kết nối duy nhất bảo toàn thứ tự message (RFC 6455 trên TCP/TLS), và proxy ghi TCP theo thứ tự tới — thứ tự byte end-to-end được giữ. Không có kênh song song nào khác.
- **Reconnect:** không có tự reconnect — khớp bản gốc (gốc cũng không có; mất kết nối là văng về đăng nhập). Về nguyên tắc **không thể** resume giữa chừng: khoá cipher được cấp lại trong cipher header của mỗi kết nối mới, nên reconnect = kết nối mới + đăng nhập lại từ đầu.
- **Tab ẩn:** callback WS và `Breathe()` đều gắn với vòng đời trang; tab ẩn lâu có thể bị trình duyệt bóp timer/rAF — kết nối có thể bị NetConnectAgent coi là timeout. Cần tính ở bước vỏ web (cùng cảnh báo đã ghi ở báo cáo bước 2).
- **Hai kết nối đồng thời:** gateway và world là 2 đối tượng/2 WebSocket riêng (như gốc); proxy đếm giới hạn theo từng kết nối — người chơi dùng 2 slot trong `PT_RELAY_MAX_CONN`, đã tính trong mặc định 200.
