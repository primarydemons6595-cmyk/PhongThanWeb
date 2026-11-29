# TUNNEL.md — Link test công khai cho bản web Phong Thần (VM-hosted)

Ngày dựng: 2026-11-29. Server: `final-build/server.js` (tĩnh + relay WebSocket
cùng cổng 8931) phục vụ `final-build/dist/`. Tunnel: **Pinggy free** qua SSH
remote-forward, SSH đi ra bằng HTTP CONNECT qua egress proxy của runtime
(`~/workspace/xyj-server-pc/tools/tsconnect.py` làm ProxyCommand) — đúng đường
đã chứng minh được ở dự án khác ngày 2026-11-06.

## LINK TEST (đang sống)

- **https://gywsb-2a04-4e41-8-2871--36aa-a871.free.pinggy.net/client.html**
- Dự phòng (cùng tunnel): https://pudxr-2a04-4e41-8-2871--36aa-a871.run.pinggy-free.link/client.html

Cách vào: mở link → Pinggy free hiện **trang cảnh báo "Caution"** ở lần vào
đầu tiên trên mỗi trình duyệt → bấm nút **"Enter"** một lần (nó đặt cookie
bỏ qua) → trang game nạp. Các lần sau trong cùng trình duyệt không hiện nữa.

### Thời hạn / giới hạn của link — ĐỌC KỸ

- Phiên Pinggy free bắt đầu **14:16 UTC (21:16 giờ VN) 2026-11-29**, hết hạn
  sau **~60 phút → khoảng 15:16 UTC (22:16 giờ VN)**. Đây là giới hạn của
  Pinggy free (không đăng nhập tài khoản), không phải lỗi bản build.
- Khi phiên hết hạn hoặc tunnel rớt, tiến trình giám sát
  `tunnel/run-tunnel.sh` **tự reconnect sau 5 giây** và Pinggy cấp **URL
  MỚI** (URL cũ chết hẳn). URL hiện hành luôn nằm ở
  `final-build/tunnel/current-url.txt` trên VM — khi link trên không vào
  được nữa, hỏi lại agent để lấy URL mới từ file đó.
- **Lần tải đầu qua link này RẤT chậm**: đã đo thực tế — tiền nạp ~7.900
  file đi qua tunnel đạt ~3 file/giây (1.896 file trong 600 giây test), vì
  mỗi file là một request HTTPS vòng qua proxy egress → Pinggy → SSH.
  Nạp đủ có thể mất **~30–45 phút** qua link; để nguyên tab chạy, đừng
  reload. (Chạy local bằng gói zip trên máy user thì chỉ 1–3 phút. Các lần
  mở sau nhanh hơn nhờ cache IndexedDB của trình duyệt.)

## GIỚI HẠN QUAN TRỌNG VỀ ĐĂNG NHẬP (đính chính của user 2026-11-29)

- IP **160.30.200.169 KHÔNG phải server của user** — đó là server của
  người khác. Server thật của user là **local trong LAN của user**, VM này
  không tới được. 125.253.114.252 (FS Seaweed) cũng là server người khác.
- Đã gỡ theo đính chính, chỉ áp cho **bản chạy trên VM**:
  - `final-build/server.js` dòng 18: `RELAY_WHITELIST` giờ chỉ còn
    `{ '127.0.0.1': [5622, 6666] }` (đã kiểm: request relay tới
    160.30.200.169 và 125.253.114.252 đều bị log `REJECT`).
  - `final-build/dist/data/serverlist.ini`: cả 4 địa chỉ (Region_0
    "Máy Chủ Online" 2 mục + Region_1) đã đổi thành `127.0.0.1`.
  - Server đã khởi động lại sau khi sửa (supervisor tự restart), kiểm
    chứng lại: client.html 200, relay chỉ còn chấp nhận 127.0.0.1.
- Vì vậy bản VM-hosted qua link này **chỉ test được: boot, màn hình đăng
  nhập, thao tác gõ/click**. KHÔNG đăng nhập thật vào server của user
  được từ bản này. Muốn đăng nhập server local của user từ một bản
  web-hosted thì phía user phải có đường vào từ internet tới server local
  (ví dụ user tự mở tunnel từ máy của user) — ngoài phạm vi việc này.
- **Bản nối được server local của user là gói zip đã giao**
  (`~/workspace/your_files/PhongThanWeb-Test-v1.zip`): server.js trong gói
  chạy ngay trên máy user, relay tại chỗ, whitelist có 127.0.0.1.
  ⚠️ Lưu ý khi dùng gói: `serverlist.ini` trong gói vẫn còn Region_0 trỏ
  160.30.200.169 (server người khác) — hãy chọn **Region_1 (bản Offline,
  127.0.0.1)** khi đăng nhập, hoặc sửa 2 dòng `0_Address`/`1_Address` của
  Region_0 trong `data/serverlist.ini` của gói thành 127.0.0.1. Whitelist
  relay trong gói cũng còn chứa 2 IP lạ đó (vô hại khi chạy local vì
  serverlist quyết định đích kết nối, nhưng nên gỡ cho sạch ở bản gói sau).
- Minh bạch: đính chính tới **trong lúc** một phiên test boot CDP đang
  chạy dở trên server cũ — phiên đó đã tự nối relay → 160.30.200.169 hai
  lần ở mức TCP connect (log `[relay] connect 160.30.200.169 5622`, đây là
  bước gateway tự nối khi boot, **không có đăng nhập/gói tài khoản nào**).
  Ngay khi nhận đính chính: đã dừng phiên test + tắt Chrome, gỡ whitelist
  + serverlist, restart server và kiểm lại REJECT như trên.

## Bằng chứng kiểm chứng (số liệu thật)

| Kiểm tra | Kết quả |
|---|---|
| Local `GET /client.html` | **200** |
| Local Range `client.wasm` bytes=0-16383 | **206**, Content-Range …/3105251 |
| Local WebSocket upgrade `/tcp?host=127.0.0.1&port=5622` | **101** Switching Protocols |
| Local boot Chrome headless (CDP, server đang chạy này) | `page.log`: `[stage] UiStart.ready`; PAGE STATE frames=23, lastPresent 1024×768 format 555, accessCount 7.533, vòng tick chạy đều |
| Qua tunnel: `GET /client.html` (curl vòng qua egress proxy) | **200**, 19.529 B, 1,7 s |
| Qua tunnel: `HEAD /client.wasm` | **200**, application/wasm, 3.105.251 B, Accept-Ranges: bytes |
| Qua tunnel: Range | **206** |
| Qua tunnel: WebSocket tới relay | Server log ghi nhận `[relay] connect 127.0.0.1 5622` từ request qua tunnel (sau đó TCP ECONNREFUSED vì VM không có Bishop local — đúng dự kiến); request tới host lạ qua tunnel bị `REJECT` |
| Qua tunnel: Chrome headless mở link | Sau khi bấm "Enter" ở trang Caution: trang thật nạp, title `PTW preload hb=9 … f=config.ini`; test 600 s: accessCount 1.896 file và vẫn đang tiền nạp (`still waiting on run dependencies: ptw-preload`) — chưa kịp tới UiStart.ready trong cửa sổ test vì tốc độ tunnel (xem giới hạn ở trên), không có lỗi nạp nào ngoài các 404 file tên GBK đã biết |

## Cơ chế giữ sống + cách khởi động lại

systemd user service không dùng được trong VM này (`systemctl --user` báo
"Failed to connect to bus: No medium found" — file unit
`~/.config/systemd/user/phongthan-web.service` đã viết sẵn, chỉ dùng được
nếu sau này có D-Bus user session). Cơ chế đang dùng thực tế: **vòng lặp
giám sát (supervisor)** chạy bằng `setsid nohup`, tự restart khi chết:

- Server: `tunnel/run-server.sh` (PID supervisor 2048 → node PID 2366),
  log `tunnel/server-supervisor.log`. Kiểm tra:
  `curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8931/client.html`
- Tunnel: `tunnel/run-tunnel.sh` (PID supervisor 2740), log
  `tunnel/pinggy.log`, URL hiện hành ở `tunnel/current-url.txt`.
- `tunnel/local-auth-proxy.py` (127.0.0.1:18080, PID 3278): chỉ phục vụ
  việc kiểm chứng bằng Chrome headless trên VM (Chromium không dùng
  credential nhúng trong `--proxy-server`); user không cần nó.

Khởi động lại toàn bộ khi VM/tunnel chết — 2 lệnh:

```bash
setsid nohup ~/workspace/phong-than-offline/web-port/final-build/tunnel/run-server.sh >/dev/null 2>&1 &
setsid nohup ~/workspace/phong-than-offline/web-port/final-build/tunnel/run-tunnel.sh >/dev/null 2>&1 &
# URL mới (sau ~10-25 giây): cat ~/workspace/phong-than-offline/web-port/final-build/tunnel/current-url.txt
```

## Chưa làm / chưa chứng minh được

- Chưa chứng minh boot **trọn vẹn tới UiStart.ready qua chính link
  tunnel** trong một cửa sổ test — bị giới hạn tốc độ tiền nạp của
  Pinggy free (~3 file/giây). Boot trọn đã chứng minh trên cùng server/
  cùng bản build ở đường local.
- Chưa thử Serveo/localhost.run (Pinggy đạt yêu cầu HTTPS + WebSocket
  nên dừng ở lựa chọn 1 theo đúng thứ tự ưu tiên).
- Âm thanh (giai đoạn D) vẫn chưa có — ngoài phạm vi việc này.
