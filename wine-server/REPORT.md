# Báo cáo: thử chạy cụm game server Phong Thần (Windows) bằng Wine trên VM Linux

Ngày thử: 2026-11-29. Người thực hiện: Wesker (subagent). Nguyên tắc: chỉ khẳng định "chạy" khi có cổng TCP lắng nghe + log khởi động làm bằng chứng.

## Kết luận ngắn

**Chạy được một phần, ở mức bằng chứng rõ ràng:**

- **PhongThanRelay.exe → cổng 5003 LISTENING** (lặp lại được nhiều lần, lần nhanh nhất ~8 giây).
- **GameServer.exe → cổng 6666 LISTENING** (ở lần chạy #2) và log cho thấy nó thực sự nạp hàng loạt script Lua của game — tức là chạy nghiệp vụ thật, không chỉ mở cổng. Sau đó bị hệ thống giết (SIGKILL) khi cả cụm cùng chạy vì trần bộ nhớ của VM.
- **Goddess.exe (5001) và Bishop.exe (5622) — CHƯA chạy được**: đều là ứng dụng GUI, bị tắc ở khâu khởi tạo giao diện đồ hoạ của Wine dưới qemu (chi tiết ở dưới). Đã thử nhiều vòng, nhiều cách, vẫn chưa qua được.
- **PhongThanAccountServer.exe — chưa đánh giá tới nơi**: nó cũng là ứng dụng GUI (cùng nhóm tắc như Goddess/Bishop) và ngoài ra còn cần MSSQL — theo yêu cầu vòng này không cài SQL Server nên không kết luận sâu hơn.
- Hệ quả: **chưa test được "trọn vòng" bản web → relay → Bishop**, vì Bishop (cổng 5622, nơi client web nối vào) chưa mở được cổng.

Cây thư mục Server gốc **không bị đụng vào** (chỉ đọc/copy). Mọi thứ chạy trên bản sao tại `wine-server/run/`. Không sửa file cfg nào — đối chiếu cfg thật cho thấy tất cả đã trỏ 127.0.0.1 sẵn (Bishop.cfg: AccSvr 5002, RoleSvr 5001, ClientOpenPort 5622, GameSvrOpenPort 5632; Goddess.cfg: Port 5001; ServerCfg.ini: Gateway 5632, Database 5001, Relay 5003, GameServer 6666; PhongThanRelay.ini: 5003).

## Môi trường và các "bức tường" đã xác minh bằng bằng chứng

VM này bị khoá chặt hơn một máy Linux thường:

1. **Seccomp chặn toàn bộ ABI syscall 32-bit (i386)**: mọi tiến trình (kể cả PID 1) chạy dưới seccomp mode 2. Test trực tiếp: `int 0x80` (brk/mmap2/set_thread_area) đều trả `-1 EPERM`; chạy ELF 32-bit native thì ld.so chết ngay ở `brk`. → Không chạy trực tiếp được chương trình 32-bit nào.
2. **Cài wine32 bằng apt là phá hệ thống**: resolver đòi thay các gói hệ thống đã được ghim bản riêng (libzstd1, libheif1…), làm hỏng apt/dpkg. Không ép cài.
3. **Wine bản WoW64 (Wine 10.0 Kron4ek) cũng chết**: khi nạp exe 32-bit, nó gọi đúng 1 syscall bị chặn — `set_thread_area(...) = -1 EPERM` → `signal_init_process failed to allocate %fs selector` → segfault. Không có đường vòng.

## Đường đã đi được: Wine classic 32-bit + qemu-i386 + binfmt_misc

- **Wine 10.0 bản "classic" của Kron4ek** (bin/wine là ELF 32-bit thật, wineserver 64-bit native) tại `wine-server/wine-classic/wine-10.0-amd64/`.
- **qemu-i386** (user-mode, bản 8.2.2 rồi nâng lên **10.0.13** lấy từ Debian trixie) đăng ký qua **binfmt_misc** để kernel tự chuyển mọi ELF 32-bit qua qemu. Lưu ý: đăng ký binfmt chỉ sống trong cùng phiên mount namespace với cây tiến trình Wine — vì vậy có script supervisor `start-servers.sh` gom tất cả vào một phiên.
- Runtime 32-bit (glibc 2.39, libstdc++6, libX11/libXext…, **libfreetype6**) được bung từ gói .deb tải về (không cài vào hệ thống) vào `wine-server/i386root/`.
- Các exe server là ứng dụng tạo cửa sổ → cần màn hình ảo **Xvfb :99** (`-maxclients 1024`, vì mặc định 256 kết nối X bị các tiến trình Wine dùng cạn, gây lỗi "Maximum number of clients reached").
- `QEMU_CPU=max` là bắt buộc: với CPU mặc định của qemu, tiến trình Wine crash vòng lặp vì ngoại lệ FPU giả (`0xc0000090` tại 0x40C738, 154 lần trong log Goddess) — đặt `max` thì hết hẳn lỗi này.
- Mốc đã đạt: `wineboot --init` tạo prefix win32 sạch (`wine-server/prefix32`), `wine cmd /c echo` chạy đúng — **Wine 32-bit chạy thật trên VM này**.

## Kết quả từng tiến trình

| Tiến trình | Loại (PE subsystem) | Cổng kỳ vọng | Kết quả | Bằng chứng |
|---|---|---|---|---|
| PhongThanRelay.exe | Console (3) | 5003 | ✅ LISTENING | `ss`: `127.0.0.1:5003 users:(("wineserver",…))`; run-once: "port 5003 LISTENING (after ~8s)" |
| GameServer.exe | Console (3) | 6666 | ✅ LISTENING (lần #2), nạp script Lua thật; bị SIGKILL khi cả cụm chạy chung (trần RAM) | `ss`: `0.0.0.0:6666`; log `gameserver.log` đầy dòng nạp script `\script\item\...`; dòng "8098 Killed" trong supervisor.log |
| Goddess.exe | GUI (2) | 5001 | ❌ Không mở cổng (đã chờ tới 400 s) | Tiến trình sống nhưng đứng yên (futex wait, 0% CPU); xem phân tích lỗi bên dưới |
| Bishop.exe | GUI (2) | 5622 | ❌ Không mở cổng (chờ 150–300 s) | Cùng mẫu lỗi như Goddess |
| PhongThanAccountServer.exe | GUI (2) | 5002 | ⏸ Chưa đánh giá được | Mới khởi động ngắn ở lần #2; vướng cả lỗi GUI lẫn MSSQL |

### Phân tích lỗi của nhóm GUI (Goddess/Bishop)

- Thiếu FreeType 32-bit: log có dòng *"Wine cannot find the FreeType font library… version of FreeType greater than or equal to 2.0.5"*. Khi chưa có FreeType, luồng GUI crash trong `gdi32.dll` của Wine: `Unhandled illegal instruction at address 7F55C93B` — mổ file ra thì địa chỉ đó (RVA 0x3C93B) là một lệnh `mov` thường đọc qua con trỏ hỏng (không phải lệnh lạ) — tức lỗi truy cập bộ nhớ trong đường khởi tạo GDI/font dưới qemu.
- Sau khi bổ sung libfreetype6:i386 (+ libpng16…): **hết crash**, nhưng tiến trình chỉ đứng chờ (futex) và không mở cổng lắng nghe, dù chờ tới 400 giây. Nâng qemu 8.2.2 → 10.0.13 cũng không đổi kết quả.
- Nhận định: tắc ở khâu khởi tạo GUI/GDI của Wine khi chạy qua qemu-i386 trên VM này. Đây là bài toán tương thích tầng giả lập, không phải lỗi của bộ server (cùng bộ exe đó, hai tiến trình console chạy tốt; trên Windows thật cụm này vẫn chạy như anh vẫn dùng).

## Các giới hạn môi trường khác (đã gặp thật)

- **Trần bộ nhớ**: cell VM có giới hạn ~6 GB dùng chung. Khi cả cụm + qemu cùng chạy, tiến trình lớn bị SIGKILL (GameServer ở lần #2, Goddess ở lần #3 — log supervisor ghi rõ "Killed").
- **Tiến trình nền bị runtime thu dọn**: cây tiến trình chạy nền từ phiên làm việc của agent bị xoá sau vài phút (supervisor biến mất không log ở lần #4; run-once bị cắt giữa chừng). Vì vậy **không thể để lại một cụm server chạy thường trực từ phiên này** — bằng chứng nằm ở log, và muốn chạy lại thì dùng script kèm theo.
- Tốc độ giả lập qemu chậm: GameServer có lần mở cổng 6666 trong ~90 s, có lần 150 s chưa xong.

## MSSQL / AccountServer — kết luận và phương án

- AccountServer vướng 2 lớp: (1) cùng lỗi GUI như Goddess/Bishop — chưa qua nổi khởi tạo, chưa nói tới DB; (2) theo `server.ini` nó kỳ vọng MSSQL (tài khoản `sa`). Vòng này không cài SQL Server Linux/docker theo yêu cầu.
- Phương án khả thi nhất, theo thứ tự:
  1. **Chạy cụm trên máy Windows thật hoặc VPS Windows** — bộ exe này vốn chạy tốt trên Windows; đây là đường chắc chắn nhất nếu muốn test online thật (kèm SQL Server Express).
  2. **Trên VM Linux thường (không bị seccomp như VM này)**: Wine 32-bit chạy native không cần qemu — khả năng cao cả cụm chạy được; điểm tắc hiện tại phần lớn do tầng qemu + sandbox của VM này.
  3. **Cho mục tiêu offline**: dùng bản server nhúng trong client đã làm ở dự án Phong Thần Offline (không cần cụm tiến trình riêng, không cần MSSQL) — đường đã có sẵn, nhẹ nhất.
  4. Nếu vẫn muốn cứu đường Wine+qemu trên VM này: cần mổ sâu khâu khởi tạo winex11/GDI dưới qemu (bật `WINEDEBUG=+x11drv,+gdi` bắt trace, thử bản Wine khác) — việc dài, kết quả không chắc.

## File và cách chạy lại

- `wine-server/start-servers.sh` — supervisor: đăng ký binfmt (qemu 10), bật Xvfb, khởi động lần lượt Goddess → Bishop → Relay → GameServer, ghi `logs/STATUS.txt` + log riêng từng tiến trình (AccountServer đang tắt trong script, kèm ghi chú).
- `wine-server/run-once.sh` — bản chạy một lần để thu bằng chứng rồi tự dọn dẹp; kết quả ở `logs/run-once.log`.
- `wine-server/logs/` — toàn bộ log các lần chạy (supervisor.log, goddess.log, bishop.log, relay.log, gameserver.log, run-once.log…).
- Prefix Wine: `wine-server/prefix32` (đã tắt AeDebug debugger để tránh vòng lặp winedbg crash).
- Trạng thái lúc bàn giao: **không còn tiến trình Wine/qemu/Xvfb nào chạy, không cổng nào của cụm đang mở** (đã dọn sạch; các PID đã dùng: supervisor lần cuối 6041/17725…, run-once: relay 21103, gameserver 21204, goddess 23757 — tất cả đã chết).

## Việc còn lại

1. Quyết định hướng đi cho Goddess/Bishop (theo các phương án ở trên) — đây là điều kiện để mở 5622 và test trọn vòng bản web.
2. Nếu chọn VPS Windows/máy thật: mang theo bộ `run/` + cfg hiện tại (đã chuẩn 127.0.0.1) và chuẩn bị MSSQL cho AccountServer.
3. Test trọn vòng web (relay → Bishop 5622 → cipher header) chỉ làm được sau khi Bishop mở cổng.
