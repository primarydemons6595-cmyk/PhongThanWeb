# BÀN GIAO CHO CODEX — Dự án Phong Thần Web (client web + server web)

Ngày bàn giao: 2026-11-29. Gói: `PhongThanWeb-BAN-GIAO-CODEX-v1` (repo GitHub `PhongThanWeb` + zip song song cùng nội dung).

Mục tiêu của dự án: đưa client Phong Thần (source C++ gốc của Kingsoft JX, build VC6)
lên trình duyệt bằng cách biên dịch sang WebAssembly với Emscripten, giữ nguyên
game server gốc (cluster Bishop/Goddess/GameServer chạy trên máy của user).
Đây là cùng cách bản web FS Seaweed (choi.fsseaweed.fun) đã làm, được phân tích
làm tham chiếu — xem `web-port/survey/web-emscripten-v1.md`.

---

## 1. Kiến trúc tổng thể

- **Client web = source C++ gốc biên dịch bằng Emscripten** (không viết lại, không giả lập x86).
  Entry là `WinMain`/`GameInit` của GameClient; vòng lặp chính chạy bằng
  `emscripten_set_main_loop` (game tự canh 18 tick/s).
- **Nguyên tắc bất biến của toàn bộ port:** mọi thay đổi C++ đều bọc trong
  `#if defined(__EMSCRIPTEN__)`; nhánh Win32/VC6 giữ nguyên 100% hành vi.
  File gốc trước khi sửa đều có backup trong thư mục `backup*` của từng bước.
- **Render:** engine vẽ phần mềm vào back buffer (Represent2/KCanvas). Điểm present
  là `KRepresentShell2::RepresentEnd()` → hợp đồng JS `ptw_js_present(buffer,w,h,pitch,format)`
  (header `Represent2/PtWebPresent.h`). **Định dạng pixel là RGB_555, không phải 565**
  (trắng = 0x7FFF; mask canvas `RGB_555` trong KCanvas.cpp nhánh EMSCRIPTEN;
  shader WebGL phải ép alpha = 1 vì bit alpha của 555 luôn 0). Sai điểm này là
  hình bị trong suốt hoặc lệch màu.
- **Mạng:** client nói chuyện qua một điểm cắm duy nhất `IClient` (Rainbow/NetConnectAgent).
  Bản web cài `PtWebRelayClient` (2 file MỚI, không sửa file gốc — xem step3-relay):
  mở WebSocket tới relay, relay chuyển tiếp byte thô TCP tới game server.
  Cipher header nằm ở `CSocketClient::WaitAndVerifyCipher()` (SocketClient.cpp:556-649,
  34 byte, ProtocolType 0x20, khoá = ~key) — relay KHÔNG giải mã, chở byte end-to-end.
  URL relay do JS cấp qua `ptw_js_relay_url`.
- **File ảo:** dữ liệu game nạp vào MEMFS của Emscripten trước khi boot
  (dependency `ptw-preload`). Manifest dạng FS `[path,size,version]`.
  Điểm shim IO C++ thật sự duy nhất là `XPackFile → ptw_js_read_range`
  (đọc .pak theo trang 16 KB bằng HTTP Range); còn lại chảy qua
  KIniFile → KFile → MEMFS. Tiền nạp hiện tại dùng **một file bundle duy nhất**
  (`final-build/make-bundle.js` → `dist/data/ptw-bundle.bin` + `.gz` + `.json`,
  shell tải 1 request rồi bung vào MEMFS/IndexedDB; id = sha256 header để kiểm cache).
- **Âm thanh:** bề mặt DirectSound nhỏ; MP3 qua mp3lib.dll được thay bằng
  WebAudio `decodeAudioData`. Header `PtWebSound.h` đã viết (step6), CHƯA nối vào
  bản chạy — hiện tại DirectSound là stub im lặng.
- **Server web (`final-build/server.js`, Node stdlib thuần):** phục vụ tĩnh thư mục
  `dist/` (có HTTP Range 206) + relay WebSocket→TCP tại `/tcp?host=&port=`,
  cổng mặc định 8931 (đổi bằng env `PTW_PORT`).

## 2. Trạng thái đã kiểm chứng (có bằng chứng)

- Toàn bộ client liên kết thành wasm, **boot tới màn hình đăng nhập Phong Thần thật**
  trong Chrome headless: nền đúng màu, gõ/click vào ô Tài khoản được qua hàng đợi
  input JS (`__ptwInputQueue → ptw_js_poll_input → UiProcessInput` WM_*).
  Chuỗi boot: GameInit → PakList loose 88.573 mục → ChatFilter 3.150 dòng →
  ~5.600 script Lua → `UiStart.ready`. Xem `final-build/REPORT.md` và
  `final-build/build/shot-login-final.png`.
- **Đã boot tới màn hình đăng nhập trên điện thoại Android thật của user** qua link
  tunnel công khai (29/11/2026, log stage Breathe.* chạy đều). Hai lỗi mobile
  phát hiện ở lần test đó (màu sai trên WebGL + không gõ được) đã sửa và kiểm
  chứng xong — xem mục 5(b).
- Relay đã kiểm: WebSocket upgrade 101, whitelist chặn đúng (host lạ bị REJECT),
  gateway connect được tới Bishop khi có server nghe ở 127.0.0.1.
- **CHƯA kiểm chứng qua được bước đăng nhập**: Bắt đầu → chọn server → danh sách
  nhân vật → vào thế giới. Đây là mốc kiểm chứng tiếp theo.
- 6 bước nền đã xong và có báo cáo + test riêng trong `web-port/`:
  (1) dịch 48 khối `__asm` x86 sang C (test 20/20 + 24/24);
  (2) điểm present; (3) transport relay + proxy Node (test 8/8 + 27/27);
  (4) stub KWin32.h — 11/12 TU Engine cốt lõi sạch dưới emcc (2 lỗi còn lại của
  KDrawDotFont là lỗi sẵn trong source gốc); (5) tool manifest/hotlist;
  (6) Lua 4.0 biên dịch chạy được dưới emcc/node, phân loại IO + âm thanh.

## 3. Cách chạy bản web

Cách 1 — bản đóng gói sẵn (cho user test trên Windows):
```
final-build/package/PhongThanWeb/  →  chạy CHAY-BAN-WEB.bat  (cần Node.js LTS)
→ mở http://127.0.0.1:8931/client.html
```
(`package/CHAY-BAN-WEB.bat` + `HUONG-DAN.txt` nằm ở `final-build/package/`.)

Cách 2 — bản dev (đang được phục vụ trên VM):
```
cd final-build && node server.js        # PTW_PORT=8931 mặc định, phục vụ dist/
```

## 4. Cách build lại wasm

- Cần **emsdk 7.0.1** (trên VM này ở `~/workspace/tools/emsdk`; cài mới thì
  `TAR_OPTIONS=--no-same-owner`). Lưu ý: emcc KHÔNG định nghĩa `__linux`.
- `final-build/build-src/` là **bản sao build** của source đã áp các transform
  dành riêng cho build web (đừng build trực tiếp từ cây source gốc ở mục 7 —
  xem `final-build/REPORT.md` mục các lỗi chặng cuối: transform for-scope từng
  phá stack trong bản sao build; source thật không bị đụng).
- Biên dịch: `cd final-build && bash compile_all.sh` (dùng `build/tu-list.txt`,
  cờ trong script: `-std=gnu++98 -fdeclspec -fms-compatibility -fms-extensions
  -include stubs/ptweb_compat.h`, include path trỏ vào build-src + stubs).
  Liên kết và đóng gói dist theo `final-build/gen_build.py` + các script trong
  `final-build/build/` (trong đó có bộ `cdp-*.js` để kiểm chứng boot bằng
  Chrome headless qua CDP — nên dùng lại khi sửa xong bất cứ thứ gì).
- Vỏ JS nguồn: `final-build/web/` (`client.html`, `ptweb-library.js`,
  `README-web.md`); bản đã triển khai nằm ở `final-build/dist/client.html`.
  Thư viện JS cho Emscripten dùng `$PTW` + `__deps` (đừng khai `var PTW` ở
  top-level trong --js-library, Emscripten sẽ vứt mất).
- Sau khi đổi dữ liệu trong dist: chạy lại `node make-bundle.js` để sinh
  bundle tiền nạp mới.

## 5. Danh sách việc còn lại (theo thứ tự ưu tiên)

### (a) Cơ chế tải file theo nhu cầu để VÀO ĐƯỢC MAP — việc lớn nhất, chưa làm
- Gói hiện tại chỉ có **170 MB / 7.541 file** trong `final-build/dist/` (manifest
  dist: 7.792 mục; bundle tiền nạp: 7.533 file / 69,3 MB, bản .gz 10 MB).
  Đủ cho boot + đăng nhập, **THIẾU TOÀN BỘ thư mục `maps`** (572 MB / 60.447 file
  .wor + region .dat) và phần lớn `spr` (4,1 GB). Cây dữ liệu client ĐẦY ĐỦ là
  **5,1 GB / 89.256 file** — KHÔNG nằm trong gói này (xem mục 7).
- Hướng làm (đúng cách FS Seaweed đã làm): server web giữ toàn bộ cây dữ liệu;
  trình duyệt chỉ tiền nạp phần đăng nhập; khi game mở file chưa có trong MEMFS
  thì tự fetch bổ sung (fetch-on-miss) và cache vào IndexedDB
  (`phongthan-web-cache`, trần 2.048 MB như bản tham chiếu). Manifest toàn cây
  **92.666 mục đã sinh và kiểm khớp 92.666/92.666** — ở
  `web-port/step5-manifest/sample-output/game-manifest.json` + tool ở
  `web-port/step5-manifest/tools/` (make_manifest.py / make_hotlist.py /
  verify_manifest.py, Python stdlib). Hotlist hiện mới là seed 1.309 mục;
  hotlist thật cần ghi log truy cập theo hợp đồng trong README của tools.
- **Tên file map là tiếng Trung mã GBK** — một số file GBK hiện nạp qua HTTP bị
  lỗi tên; cần chuẩn hoá mã hoá tên khi phục vụ/fetch (đây là lỗi đã biết, chưa sửa).

### (b) Lỗi mobile — ĐÃ SỬA + ĐÃ KIỂM CHỨNG (chi tiết: `final-build/FIX-MOBILE.md`)
Hai lỗi lộ ra khi user test thật trên Android (29/11 23:04), đã sửa xong trong
`dist/client.html` + `dist/client.js` và nguồn `web/ptweb-library.js`
(backup trước sửa ở `final-build/backup-fixmobile/`, ảnh kiểm chứng ở
`final-build/fix-mobile-shots/`):
- **Màu solarize trên điện thoại:** đường present có 2 nhánh — desktop headless
  đi nhánh Canvas2D (đúng), điện thoại có WebGL thật nên đi nhánh GL, mà nhánh
  GL nạp pixel 555 thẳng vào texture `UNSIGNED_SHORT_5_5_5_1` (kỳ vọng kênh
  lệch 1 bit) → mọi kênh lệch đúng 1 bit, rỉ sang nhau. Đã sửa: nhánh GL repack
  từng word thành `(word << 1) | 1` khi format là 555. Kiểm chứng bằng so pixel
  (PIL): RMSE của nhánh GL so với ảnh chuẩn 2D giảm từ **50,43 (trước sửa)
  xuống 0,38 (sau sửa, lệch tối đa 2/255)** — hai nhánh cho ảnh như nhau.
- **Không gõ được trên điện thoại:** ô `#ime` (neo bàn phím mềm) nằm ngoài
  viewport (-9999px) nên Android Chrome từ chối mở bàn phím; canvas cướp lại
  focus sau mousedown; không có nút gọi bàn phím. Đã sửa: `#ime` đưa vào trong
  viewport, thêm nút **"⌨ Hiện bàn phím"**, chạm canvas thì preventDefault +
  focus `#ime` (kể cả touchend/pointerup/dblclick), cầu nối nhập liệu viết lại
  theo diff giá trị ô vào đúng `__ptwInputQueue` (xử lý composition tiếng Việt
  + chống trùng keydown/input). Kiểm chứng bằng CDP (chạm mô phỏng +
  Input.insertText): chạm ô Tài khoản → `#ime` nhận focus ✓; gõ `testweb`
  hiện trong ô ✓; Backspace cả 2 kiểu (keydown trần và kiểu Gboard) đều xoá
  đúng 1 ký tự ✓. Điểm duy nhất chưa xác nhận 100% là bàn phím Android *hiện
  hình* trên máy thật của user (phụ thuộc cử chỉ chạm — đã xử lý cả 3 đường).
- **Preload một file cũng đã hoàn thiện trong cùng vòng sửa này:** boot bằng
  bundle ở local tới màn hình đăng nhập trong **~12 giây**; tải
  `ptw-bundle.bin.gz` (10.014.862 B) qua tunnel Pinggy mất **8,44 giây**
  (~1,19 MB/s) so với ~45 phút nạp lẻ trước đây; lần sau dùng cache IndexedDB
  `phongthan-web-bundle`. Fallback nạp lẻ vẫn giữ nguyên khi gói lỗi.
- LƯU Ý cho các lần đóng gói sau: bản trong `final-build/package/PhongThanWeb/`
  của gói bàn giao này ĐÃ được nạp lại từ dist đã sửa (client.html/client.js/
  client.wasm/data) — các bản zip cũ hơn (vd PhongThanWeb-Test-v1) vẫn chứa
  bản chưa sửa, đừng dùng làm nguồn.

### (c) 88 file .spr trong update.pak dùng compression flag 17 — chưa trích được
- Công cụ + phân tích ở `final-build/spr-flag17/` (extract_flag17.py, REPORT.md).
  Chỉ ảnh hưởng khi vào thế giới, không chặn đăng nhập.

### (d) Âm thanh (giai đoạn D, tùy chọn sau cùng)
- Chưa làm: nối `PtWebSound.h` (đã viết, xem step6-round2/REPORT.md — có bảng
  ánh xạ DirectSound → WebAudio) vào bản chạy; hiện game chạy im lặng.

### (e) Bảo mật — serverlist / whitelist (ĐÃ đính chính trong gói này)
- Server game thật của user là **LOCAL** (chạy trên máy/LAN của user, không có IP công khai).
- **160.30.200.169 và 125.253.114.252 là server của NGƯỜI KHÁC — TUYỆT ĐỐI không
  kết nối/đăng nhập vào đó.** Gói bàn giao này đã theo bản đính chính:
  `final-build/server.js` whitelist CHỈ còn `127.0.0.1` (cổng 5622/6666);
  `dist/data/serverlist.ini` cả 4 địa chỉ đều 127.0.0.1; bản sao trong
  `final-build/package/PhongThanWeb/` (server.js + data/serverlist.ini +
  HUONG-DAN.txt) cũng đã được sửa tương tự khi đóng gói (bản staging cũ còn
  chứa IP lạ, đã thay bằng 127.0.0.1 và ghi chú đính chính trong HUONG-DAN.txt).
  Các báo cáo/log lịch sử trong gói có thể còn nhắc 2 IP trên như dữ kiện quá
  khứ — chỉ là tài liệu, không phải cấu hình chạy.

## 6. Game server trên Linux (tham khảo — hướng phụ, đã có kết luận)
- `wine-server/REPORT.md` + `start-servers.sh` + `run-once.sh`: thử chạy cụm
  server Windows bằng Wine trên VM Linux. Kết quả: Relay (5003) và GameServer
  (6666, nạp script Lua thật) chạy được qua Wine 10 classic + qemu-i386 + Xvfb;
  **Goddess (5001) và Bishop (5622) là app GUI nên treo trong tầng GDI của Wine
  dưới qemu**; AccountServer vướng thêm MSSQL. Kết luận: VM này không chạy trọn
  cụm được (seccomp chặn syscall i386, tiến trình nền bị thu dọn, ~6 GB RAM).
  Muốn chạy server ngoài Windows thật thì cần VPS Windows hoặc VM Linux thường
  không bị seccomp. (Chỉ kèm REPORT + script, không kèm prefix Wine/dữ liệu nặng.)

## 7. Cây thư mục trong gói

```
BAN-GIAO-CODEX.md            ← file này
final-build/                 ← bản web chạy được + build scripts + reports + tunnel/
  dist/                      ← bản triển khai (client.html/js/wasm + data 170 MB)
  package/                   ← bản đóng gói cho user chạy trên Windows (CHAY-BAN-WEB.bat)
  build/, build-src/, stubs/ ← build lại wasm (mục 4)
  web/                       ← vỏ JS nguồn
  server.js, make-bundle.js, compile_all.sh, gen_build.py, REPORT*.md, TUNNEL.md
web-port/
  survey/                    ← khảo sát port (web-emscripten-v1.md)
  asm-v1/, step2-present/, step3-relay/ (kèm proxy/relay-proxy.js),
  step4-kwin32/, step5-manifest/ (kèm tools/ + sample-output/ manifest toàn cây),
  step6-round2/              ← báo cáo + backup + test của 6 bước nền
source/PhongThanSource/      ← source C++ gốc đã sửa cho Emscripten (đường dẫn gốc
                               trên VM: ~/workspace/phong-than-offline/work/PhongThanSource)
wine-server/                 ← REPORT.md + script chạy thử Wine (mục 6)
```

**Đã lược khỏi gói (cố ý):**
- `Deploy/ProjectContent/` (1,1 GB) trong PhongThanSource — nội dung runtime
  triển khai, không phải source; phần còn lại của cây source giữ đủ
  (Sources/Headers/Lib/ThirdParty/… ≈ 130 MB). Đường dẫn gốc trên VM:
  `~/workspace/phong-than-offline/work/PhongThanSource/Deploy/ProjectContent`.
- **Cây dữ liệu loose đầy đủ 5,1 GB / 89.256 file KHÔNG nằm trong gói** (user đã
  có trên máy của mình). Trên VM nó ở
  `~/workspace/phong-than-offline/src/PhongThan-main/PhongThanRuntime-Loose/Client`.
  Đây là nguồn dữ liệu để làm việc 5(a): trỏ tool manifest (step5) vào cây này
  để sinh manifest/hotlist, và cho server web phục vụ cây này khi cài
  fetch-on-miss.
- Prefix Wine + runtime qemu/i386 (~3,1 GB) của wine-server — chỉ giữ báo cáo + script.
- File lớn nhất trong gói: `final-build/dist/data/ptw-bundle.bin` ≈ 69,8 MB
  (dưới giới hạn 100 MB/file của GitHub nên repo có đủ, không cần Git LFS).

## 8. Lưu ý vận hành khi test qua link công khai
- Tunnel Pinggy free (xem `final-build/TUNNEL.md`): mỗi phiên 60 phút, URL đổi
  mỗi phiên; trên VM, server + tunnel chạy bằng systemd service
  `phongthan-web` / `phongthan-tunnel`, URL hiện hành ở
  `final-build/tunnel/current-url.txt`. Tải lần đầu qua tunnel vẫn chậm dù đã
  có bundle — bản zip chạy local là đường test nhanh nhất.
- Chưa từng đăng nhập tài khoản nào vào server của người khác; tài khoản test
  chỉ dùng với server local của user.
