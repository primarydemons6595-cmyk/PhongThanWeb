# Báo cáo final-build — Liên kết toàn client thành bản Web chạy được

Ngày bắt đầu: 2026-11-29. Điều phối: coordinator; các giai đoạn A/B/C chạy song song bằng subagent, E do coordinator tích hợp.
Source: `~/workspace/phong-than-offline/work/PhongThanSource/`. emsdk 7.0.1 tại `~/workspace/tools/emsdk`.

## Kế hoạch theo thứ tự phụ thuộc (step6-round2 §4)
- A: factory tĩnh Represent2 + factory mạng (PtWebRelayClient) + KCanvas surface bộ nhớ + guard ddraw.h/windows.h ngoài Engine + Win32 lẻ trong GameInit.
- B: vỏ JS (client.html + ptweb-library.js: ptw_js_present / ptw_js_relay_url / ptw_js_fetch_file / ptw_js_read_range + input + userdata IndexedDB tối thiểu).
- C: XPackFile → ptw_js_read_range; 2 sửa Lua 1 dòng; loại lua.c khỏi build wasm.
- E: build script toàn client từ các .dsp (GameClient 117 TU, Core 85, Engine 137, Represent2 7, iRepresent 8, Rainbow 3, Common 24, LuaLib 26 — đếm SOURCE= trong .dsp, sẽ lọc server/tools/harness khi dựng script), đóng gói dữ liệu rút gọn + server tĩnh có Range + relay proxy, hosting/link, kiểm chứng chạy thật.
- D (âm thanh): chỉ khi A–E xong và còn dư lực.

## Trạng thái
- [đang chạy] A (subagent)
- [XONG] B — chi tiết ở REPORT-B.md + web/README-web.md. ptweb-library.js cài 5 import (present/relay_url/fetch_file/read_range/file_size), test node 29/29 + present-2d PASS. client.html có tiền nạp MEMFS, userdata IndexedDB, input queue __ptwInputQueue.
- [Coordinator đã sửa] PtWebRelayClient.cpp lệch API WebSocket emsdk 7.0.1 (phát hiện của B): emscripten_websocket_new nay nhận struct EmscriptenWebSocketCreateAttributes (đã sửa, createOnMainThread=true) và EmscriptenWebSocketMessageEvent.isText thay isBinary (đã sửa). Backup ở backup-coord/. Kiểm chứng: em++ -fsyntax-only với header thật = 0 lỗi (dùng stub include crtdbg.h ở final-build/stubs/ + -include string.h).
- [XONG] C — chi tiết ở REPORT-C.md. Tóm tắt: PtWebIo.h mới (contract ptw_js_read_range + ptw_js_file_size, đệm trang 16 KB phía C++), XPackFile.h/.cpp nhánh web tại 5 điểm chạm IO, LuaExtend.c include sửa hoa/thường, ldo.c:388 bỏ lvalue-cast (không guard, tương đương cả hai trình biên dịch). Kiểm chứng: nhánh Win32 giống hệt gốc; Lua emcc 24/24 (trừ lua.c+ltests.c; tính cả ltests = 25/25); XPackFile em++ -fsyntax-only và -c đều 0 lỗi. ZPackFile/ZSPRPackFile: mã chết, không sửa. Việc cho E: link phải có ptw_js_file_size trong js-library (đã báo cho B); xử lý KWin32.h:322 thiếu <string.h> (tạm dùng -include string.h); LuaLib biên dịch 24 file trừ lua.c/ltests.c, nhớ -fdeclspec.
- [chờ] E tích hợp

## Ghi chú môi trường
- node + python3 có sẵn; chưa thấy chromium/cloudflared trong PATH (xử lý ở khâu kiểm chứng/hosting).
- remote-storage của Muse chỉ là link tải file tĩnh, không phải web host chạy app + Range + WebSocket — đường link chính sẽ là tunnel (cloudflared) hoặc tương đương; nếu không được sẽ giao gói + script 1 lệnh và nói rõ.

## Giai đoạn E — biên dịch + liên kết (cập nhật 2026-11-29 ~03:55)
- Kiến trúc build: biên dịch từ BẢN SAO `final-build/build-src/` (source gốc giữ nguyên cho VC6). 399 TU (398 từ các .dsp + ptweb_compat + ptweb_ddraw tự viết; cộng KItemGenerator.CPP/KBasPropTbl.CPP/md5.cpp suýt sót vì đuôi file hoa).
- Chế độ chốt: `-D_STANDALONE` (chế độ single-binary của chính dự án: CORE_API/ENGINE_API rỗng) + `-std=gnu++98 -fdeclspec -fms-compatibility -fms-extensions`.
- Kết quả biên dịch: 377/399 TU qua; 22 TU lỗi còn lại đều thuộc nhóm LOẠI khỏi bản web (server GameServer/Goddess, Common winsock thuần server, Rainbow gốc, PtEmbeddedHost) — không TU client nào lỗi.
- Các nhóm sửa trên bản sao: 1.430 alias hoa/thường; transform for-scope (800 điểm) + hoist biến vòng lặp dùng sau vòng lặp (~25 điểm); wrap ép kiểu `DWORD(x)` (cú pháp MSVC); rename CloseWindow static của 74 class UI → CloseWindowStatic; gỡ `_declspec(novtable)` khỏi iCoreShell + định nghĩa key function `iCoreShell::GetItemColor` trong TU shim (bản gốc không hề định nghĩa hàm này — chỉ có bản override của KCoreShell); header compat `stubs/ptweb_compat.h` (27 đợt bổ sung: typedef/hằng/khai báo Win32-DirectX-IME) + interface stub DirectSound/DirectInput/Direct3D9 trong bản sao KWin32.h.
- ASM vòng 2 (subagent): 4 file KSprite/KPalette/KImageRes/KImageStore2 đã dịch guarded, đồng bộ vào build-src, biên dịch qua.
- LINK: phải dùng `em++` (không phải `emcc` — driver C không nạp libc++abi). **`client.js` 210 KB + `client.wasm` 3,09 MB đã liên kết thành công (rc=0)** với `--js-library web/ptweb-library.js -lwebsocket.js -Wl,--allow-multiple-definition`.
- Đang làm: đóng gói dữ liệu test (manifest/hotlist bước 5 + cây loose rút gọn quanh hotlist seed), server tĩnh có Range 206, kiểm chứng bằng Chrome headless 131 (vừa tải bản chrome-headless-shell vào ~/workspace/tools/chrome-headless), rồi mở link tunnel.

## Giai đoạn cuối — BẢN WEB CHẠY ĐƯỢC (2026-11-29, bổ sung sau mục E)

### Đã chạy được tới màn hình đăng nhập (có bằng chứng hình ảnh)
- Boot trọn: runtime → GameInit → PakList loose → ChatFilter (3.150 dòng) →
  RepresentShell → UiInit/UiPaint → CoreGetShell (Lua registry ~5.600 script)
  → UiStart → vòng lặp chính tick đều (Core Breathe + UI Heartbeat).
- **Màn hình đăng nhập vẽ ĐÚNG MÀU** (nền tiên hiệp, cửa sổ Tài khoản/Mật khẩu,
  nút "Bắt đầu trò chơi", bàn phím ảo, menu phải) — ảnh kiểm chứng:
  `build/shot-login-final.png` (bản chụp qua chrome-headless-shell).
- **Input chạy thật**: click vào ô Tài khoản + gõ "testweb" qua DOM event →
  chữ hiện trong ô (ảnh `build/shot-input-final.png`). Chuỗi: vỏ JS
  `__ptwInputQueue` → import `ptw_js_poll_input` (thư viện) → C++
  `PtWebPumpInput()` dịch sang `UiProcessInput` (WM_MOUSE*/WM_KEY*/WM_CHAR).
- **Mạng**: gateway nối qua relay WebSocket→TCP của server.js tới Bishop
  **160.30.200.169:5622** (đích trong serverlist.ini của user — "Máy Chủ
  Online"), log server `[relay] connect 160.30.200.169 5622` + client
  `[Gateway] connectted.`. Whitelist relay: 160.30.200.169, 125.253.114.252
  (FS Seaweed), 127.0.0.1 — cổng 5622/6666.

### Ba lỗi lớn đã gỡ ở chặng này
1. **Transform for-scope phá stack**: bản sao build-src từng bị chèn kiểu vào
   ~800 vòng `for (ident =`; tại EDOneTimePad.cpp biến vòng lặp bị che →
   `nPos` rác → memcpy phá stack trong CChatFilter::Initialize. Đã hoàn
   nguyên 784 điểm + hoist ~35 điểm (compiler làm oracle). Repro Node chạy
   trọn 3.150/3.150 dòng chatsent.flt. ⚠️ Thay đổi diện rộng trên BẢN SAO
   (source thật không đổi); một số header còn hoist tiềm ẩn chỉ lộ khi TU
   liên quan bị biên dịch lại (đã xử lý PhongThanWorkshopRules.h: n/i/s).
2. **`PTW is not defined`**: emscripten vứt bỏ `var PTW = {...}` top-level
   trong --js-library → present ném ReferenceError ở frame đầu, cuốn cả
   main() (trang "treo" sau UiPaint.begin). Sửa: PTW thành symbol `$PTW` +
   `ptw_js_present__deps: ['$PTW']`. (Số "1.781 frames" đo trước đây là bộ
   đếm ảo — tăng trước điểm ném lỗi; canvas đen là thật.)
3. **Sai định dạng pixel 555/565**: pipeline vẽ đóng gói 555 (trắng 0x7FFF
   đọc kiểu 565 thành cyan) nhưng canvas web khai RGB_565. Sửa: canvas web
   `m_nMask16 = RGB_555` (KCanvas.cpp nhánh EMSCRIPTEN) + shader GL ép
   alpha=1 (bit alpha của 5551 luôn 0 làm quad trong suốt).

### Dữ liệu đóng gói trong dist/
- Tiền nạp MEMFS ~7.900 file: config gốc (config.ini, package.ini,
  loose_only.flag, loose_index.bin 88.573 mục, serverlist.ini) + Ui/ (561) +
  settings/ text + script/ (5.618) + **spr art đăng nhập** (pt_login,
  PhongThan/Login, PhongThan/char, ui — 5,5 MB, chain tiền nạp `spr/` mới).
- 6 file kritikal trích từ pak Client_Original (settings/obj + 3 script).
- Paint-aid trong bản build test: ép UiPaint mỗi 15 tick (trên máy chậm
  nhánh logic của GameLoop luôn "đến hạn" nên nhánh paint chết đói; máy
  thường không cần nhưng vô hại).

### Link test / bàn giao
- **Không mở được link công khai từ VM này**: egress bắt buộc qua HTTP
  proxy của runtime — cloudflared quick tunnel lỗi TLS
  ("first record does not look like a TLS handshake"), SSH tunnel bị reset,
  Tailscale của VM là client-only (không nhận kết nối vào, theo
  ~/docs/devices/tailscale.md). Đã thử cả ba đường.
- Bàn giao thay thế: **gói `PhongThanWeb-Test-v1.zip`** (14,7 MB) tại
  `~/workspace/your_files/` — giải nén, chạy `CHAY-BAN-WEB.bat` (cần
  Node.js) → http://127.0.0.1:8931/client.html. Đã kiểm chứng gói chạy từ
  bản giải nén sạch (server.js tự tạo thư mục log + tự nhận layout gói).
- Server test trên VM vẫn chạy tại http://127.0.0.1:8931/client.html
  (chỉ tới được từ trong VM).

### Lỗi/giới hạn còn lại (trung thực)
- Chưa kiểm chứng qua được bước bấm "Bắt đầu trò chơi" → chọn server →
  danh sách nhân vật → vào thế giới trong bản web (mới tới gateway connect
  + màn hình đăng nhập tương tác được).
- Chưa có âm thanh (giai đoạn D chưa làm; DirectSound stub im lặng).
- 88 file .spr trong update.pak (compression flag 17, kpack_tool chưa giải
  được) chưa trích — cần khi vào thế giới, không chặn đăng nhập.
- Một số file tên GBK chưa nạp được qua HTTP (URL encode không khớp byte
  GBK trên đĩa) — vài ini/spr phụ còn thiếu.
- Lần tải đầu nặng (~7.900 request tiền nạp; Chrome báo
  ERR_INSUFFICIENT_RESOURCES lác đác nhưng vẫn nạp xong).
- Build dựa trên các .o đã biên dịch tăng tiến; build lại từ sạch có thể
  cần thêm vài hoist for-scope ở header ít được đụng (đã ghi chú ở lỗi 1).
