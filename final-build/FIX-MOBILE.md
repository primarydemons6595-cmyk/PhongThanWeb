# FIX-MOBILE — Sửa 2 lỗi test thật trên Android + hoàn thiện preload 1 file

Ngày: 2026-11-29 (sau ảnh chụp điện thoại của user lúc 23:04).
Phạm vi sửa: `dist/client.html`, `dist/client.js` (bản đã biên dịch) và
`web/ptweb-library.js` (nguồn, để các lần build sau giữ fix). Backup bản
trước khi sửa ở `backup-fixmobile/`. Không đụng whitelist relay/serverlist.
Ảnh kiểm chứng: thư mục `fix-mobile-shots/`.

---

## Lỗi 1 — Màu solarize trên điện thoại (ĐÃ SỬA + ĐÃ KIỂM CHỨNG)

**Hiện tượng:** nền đăng nhập loang xanh lá/xanh ngọc/tím trên điện thoại,
trong khi ảnh kiểm chứng desktop (`build/shot-login-final.png`) đúng màu.

**Nguyên nhân (đã tái hiện 100% trên desktop):** đường present có 2 nhánh.
Desktop headless ở các vòng kiểm chứng trước rơi về nhánh **Canvas2D**
(chuyển đổi 555 đúng từng bit), còn điện thoại Android có WebGL thật nên đi
nhánh **GL** (`presentGL`). Nhánh GL nạp dữ liệu pixel **555** của game
(R ở bit 14–10, G 9–5, B 4–0) thẳng vào texture kiểu
`UNSIGNED_SHORT_5_5_5_1` — kiểu này lại kỳ vọng R ở bit **15–11**, G 10–6,
B 5–1, alpha ở bit 0. Mọi kênh màu lệch đúng 1 bit, kênh nọ rỉ sang kênh kia
→ solarize/posterize như ảnh user chụp. Ép Chrome headless dùng WebGL
(SwiftShader) thì tái hiện được y hệt ảnh điện thoại.

**Cách sửa:** trong `presentGL`, khi format là 555 thì luôn repack từng
word thành `(word << 1) | 1` trước khi `texImage2D` (dịch kênh về đúng vị
trí 5551, bit alpha ép mờ đục). Format 565 khớp sẵn `UNSIGNED_SHORT_5_6_5`
nên giữ nguyên đường cũ (chỉ repack khi pitch lệch). Sửa ở cả 2 nơi:
`web/ptweb-library.js` (nguồn) và `dist/client.js` (bản đang phục vụ).

**Kiểm chứng:** ép từng nhánh bằng cách chặn `getContext` qua CDP rồi chụp
màn hình đăng nhập, so pixel bằng PIL (vùng canvas 1024×768, thu nhỏ
256×192):

| So sánh | RMSE | Ghi chú |
|---|---|---|
| GL **trước** sửa vs ảnh chuẩn 2D | **50,43** | mức lệch của lỗi |
| GL **sau** sửa vs 2D | **0,38** (max lệch 2/255) | hai nhánh cho ảnh như nhau |
| GL sau sửa vs ảnh chuẩn cũ | 2,65 | phần dư là con trỏ/cảnh động |
| Trung bình màu một mảng trời | GL-sửa = 2D = chuẩn = (124,133,115); bản lỗi = (60,134,123) | |

Ảnh: `fix-mobile-shots/shot-gl-fixed.png` (GL sau sửa, màu đúng).

---

## Lỗi 2 — Không gõ được trên điện thoại (ĐÃ SỬA + ĐÃ KIỂM CHỨNG)

**Hiện tượng:** chạm vào ô Tài khoản/Mật khẩu không hiện bàn phím Android.

**Nguyên nhân:** shell đã có sẵn một ô `#ime` ẩn làm "neo" cho bàn phím
mềm, nhưng có 3 lỗi khiến nó không hoạt động trên điện thoại thật:
1. Ô nằm ở `left:-9999px` (ngoài hẳn màn hình) — Android Chrome từ chối mở
   bàn phím cho ô nhập ngoài viewport như vậy.
2. Canvas có `tabindex=0`: sau khi handler `mousedown` focus vào `#ime`,
   hành động mặc định của trình duyệt lại focus vào **canvas**, làm `#ime`
   mất focus ngay lập tức → bàn phím không kịp hiện. (Desktop không lộ lỗi
   vì phím vật lý đi đường `keydown` toàn cục.)
3. Không có nút gọi bàn phím tường minh; handler cũ đẩy nguyên giá trị ô
   theo từng sự kiện `input` (dễ trùng/thiếu ký tự với Gboard).

**Cách sửa (chỉ `dist/client.html`):**
- `#ime` chuyển vào trong viewport: cố định ở góc dưới, 24×24, trong suốt,
  `font-size:16px`; thêm `autocorrect/autocapitalize/spellcheck` = off.
- Thêm nút **"⌨ Hiện bàn phím"** trên thanh công cụ — bấm là focus `#ime`
  (cử chỉ click trực tiếp là đường mở bàn phím tin cậy nhất).
- Chạm vào canvas: `mousedown` có `preventDefault()` (chặn canvas cướp
  focus) + focus `#ime`; focus lại ở `touchend`/`pointerup`/`dblclick`.
- Cầu nối nhập liệu viết lại theo cơ chế **diff giá trị ô**: ký tự mới →
  sự kiện `{type:'text'}` vào đúng `window.__ptwInputQueue` hiện có; ô bị
  thu ngắn → Backspace tương ứng; đang composition (gõ tiếng Việt) thì chờ
  `compositionend`. Xoá handler `input` cũ (đẩy trùng).
- Chống tính trùng 2 lần: khi `#ime` đang focus, `keydown` ký tự/Backspace
  bị **trì hoãn 60 ms** — nếu có sự kiện `input` theo sau (bàn phím đã sửa
  ô) thì thôi, nếu không (bàn phím chỉ gửi keydown trần) thì tự đẩy phím
  đó vào hàng đợi. Enter/Tab/mũi tên không sửa ô nên vẫn đi thẳng.

**Kiểm chứng** (Chrome headless + CDP, mô phỏng chạm bằng
`Input.dispatchTouchEvent`, gõ bằng `Input.insertText` — cùng cơ chế sự
kiện `input` mà bàn phím mềm thật dùng; đo độ rộng vệt chữ trong ô Tài
khoản bằng đếm pixel):

| Bước | Kết quả |
|---|---|
| Chạm vào ô Tài khoản | `document.activeElement === 'ime'` ✓ (điều kiện để bàn phím Android bật) |
| Gõ `testweb` qua đường mới | chữ hiện trong ô Tài khoản ✓ (ảnh `fix-mobile-shots/shot-touch-testweb.png`) |
| 1× Backspace kiểu keydown trần (đường trì hoãn) | vệt chữ 259px → 222px: xoá **đúng 1** ký tự ✓ |
| 1× Backspace kiểu Gboard (ô thu ngắn + sự kiện `input`) | 222px → 192px: xoá **đúng 1** ký tự ✓ |

**Mức kiểm chứng:** toàn bộ logic đã chạy thật trong Chrome với sự kiện
cảm ứng/gõ mô phỏng đúng giao thức DOM của bàn phím mềm. Việc còn lại chỉ
user mới xác nhận được 100%: bàn phím Android **hiện hình** trên máy thật
(phụ thuộc đúng cử chỉ chạm — đã xử lý cả 3 đường: chạm canvas, chạm-đúp,
nút bấm riêng).

---

## Việc 3 — Preload một file (agent trước làm dở — ĐÃ HOÀN THIỆN + ĐO)

Agent trước đã kịp để lại: `make-bundle.js`, `dist/data/ptw-bundle.bin`
(69.797.632 B), `ptw-bundle.bin.gz` (10.014.862 B), `ptw-bundle.json`
(7.533 file, id sha256 `07d88014…`) và đã nối vào `client.html`
(`ptwTryBundle()` chạy trước, hỏng mới quay về nạp lẻ). Vòng này kiểm
chứng và đo lại toàn bộ:

- **Boot bằng bundle (local):** log `[bundle] Bung gói: 7533 file…` →
  `[bundle] Tiền nạp MEMFS từ gói: 7533 file xong` → `[stage]
  UiStart.ready`, tới màn hình đăng nhập trong ~12 giây (kể cả tải gói).
  Lần vào sau dùng bản đã cache trong IndexedDB `phongthan-web-bundle`
  (đối chiếu `id` trong `ptw-bundle.json`), không tải lại.
- **Đo qua tunnel Pinggy hiện tại** (URL trong `tunnel/current-url.txt`,
  curl vòng ra internet quay vào): `ptw-bundle.bin.gz` = 10.014.862 B tải
  trong **8,44 giây** (~1,19 MB/s, HTTP 200) — so với ~**45 phút** của kiểu
  nạp 7.533 file lẻ trước đây. Trên trang, thanh trạng thái hiện % tiến độ
  tải gói và % bung gói.
- **Fallback giữ nguyên:** mọi lỗi gói (thiếu file meta, sai kích thước,
  trình duyệt không có `DecompressionStream` thì tải bản `.bin` thô…)
  đều rơi về `ptwPreloadPerFileLegacy()` như cũ.
- Chưa chứng minh được boot trọn **qua chính link tunnel bằng headless**:
  trang interstitial "Caution" của Pinggy hiện trang trắng trong headless
  (user thật bấm "Enter" qua được — đã thấy ở lần test 23:04). Đã thay
  bằng kiểm chứng curl qua tunnel (client.html 200, bundle 200/8,4s) +
  boot trọn ở local trên cùng bản build.

---

## Trạng thái chạy lúc bàn giao

- Hai unit systemd (`phongthan-web`, `phongthan-tunnel`) đã biến mất khỏi
  hệ thống trong lúc làm (không rõ ai gỡ); đã dựng lại bằng chính script
  supervisor có sẵn: `tunnel/run-server.sh` + `tunnel/run-tunnel.sh`
  (setsid/nohup, tự hồi phục). Server local trả 200, tunnel đã cấp URL mới
  — URL hiện hành luôn ở `tunnel/current-url.txt`
  (lúc viết báo cáo: `https://gyzsk-2a04-4e41-24-39a7--46a1-39a7.free.pinggy.net`).
- Gói zip cho máy user (`package/PhongThanWeb`) vẫn chứa `client.html` /
  thư viện present **cũ** — cần đóng gói lại từ `dist/` mới trước khi giao
  bản zip tiếp theo, nếu không lỗi màu + bàn phím vẫn còn trong bản zip.
