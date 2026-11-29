# Báo cáo step5-manifest — Tool sinh manifest + hotlist (bước 5 port Web/Emscripten)

Ngày: 2026-11-28. Phạm vi: chỉ viết tool Python (thư viện chuẩn) trong
`web-port/step5-manifest/`; **không sửa source C++**, không commit/push.
Dữ liệu client chỉ **đọc**, không ghi/sửa gì trong cây dữ liệu.

## File đã tạo

| File | Vai trò |
|---|---|
| `tools/make_manifest.py` | Quét cây dữ liệu → manifest JSON `[path, size, version]` |
| `tools/make_hotlist.py` | Nhật ký truy cập / seed → hotlist JSON `[path, loại, [[trang…]]]` |
| `tools/verify_manifest.py` | Đọc lại manifest, đối chiếu cây (tồn tại + size + version) |
| `tools/README.md` | Cách dùng, định dạng, hợp đồng nhật ký cho JS, cấu hình serve Range |
| `tests/test_hotlist.py` | 12 ca test cho make_hotlist |
| `sample-output/` | Manifest + hotlist + log chạy thật (liệt kê ở mục 3) |

## 1. Dữ liệu chạy thử — cây THẬT, không phải cây giả

Trong máy có sẵn hai cây client thật, đã chạy tool trên **cả hai**:

| Cây | Dạng | Quy mô |
|---|---|---|
| `src/PhongThan-main/PhongThanRuntime-Loose/Client` | Loose (đã bung pak: `spr/`, `Ui/`, `Font/`, `settings/`, `script/`…) — cây chính | 5.235,5 MB (~5,24 GB) dữ liệu vào manifest, 89.256 file trên đĩa |
| `src/PhongThan-main/Client_Original` | Đóng pak (`data/*.pak`: maps.pak 53 MB, update.pak 35 MB…) — chạy đối chiếu | 192,4 MB vào manifest, 214 file trên đĩa |

Cây loose là cây đúng để làm dữ liệu web kiểu FS Seaweed (họ cũng phục vụ cây
loose + pak lớn song song: 74.230 mục). Không cần tạo cây giả.

## 2. Quyết định định dạng đã chốt

- **Manifest**: mảng `[path, size, version]`; thư mục có mục riêng `[path + "/", 0]`
  (2 phần tử, như FS Seaweed). Path dùng `/`, giữ hoa/thường, sắp xếp ổn định theo path.
- **Version**: `base36( (size * 2654435761 + int(mtime) * 40503) mod 2^32 )` —
  công thức ghi rõ trong `make_manifest.py` và README; `verify_manifest.py`
  import chính hàm này nên hai tool không thể lệch nhau. Ý tưởng (size+mtime
  làm khoá cache IndexedDB) khớp FS Seaweed; hằng số cụ thể là của mình.
- **Loại trừ mặc định** (basename, fnmatch, không phân biệt hoa/thường):
  `*.exe *.exe.* *.dll *.dll.* *.log *.tmp *.bak *.old *~ .ds_store thumbs.db`.
  Trên cây loose loại đúng 53 file (exe/dll + các bản `.dll.*`/`.exe.*` backup),
  trên Client_Original loại 18 file.
- **Hotlist**: mảng `[path, loại, [[đầu, cuối], …]]`; loại 1 = nguyên file,
  loại 0 = pak theo **trang 16 KB**, trang gộp thành khoảng liên tục kể cả hai đầu
  (đúng mẫu FS Seaweed `[[0,42]]`, `[[0,0],[598,598]]`).
- **Hợp đồng nhật ký truy cập** (cho JS ở bước vỏ web): mỗi dòng `path` hoặc
  `path<TAB>offset<TAB>length`. Khử trùng lặp giữ thứ tự lần đầu; lần đọc sau
  vẫn cộng trang mới cho pak. Dòng chỉ có path: pak → trang 0, file thường →
  nguyên file. Dạng có offset trên file thường → vẫn nguyên file.
- **Seed** (chưa có nhật ký thật): thứ tự config.ini, package.ini, `settings/`,
  `font/`+`Font/`, `data/font.pak` (nếu có), `Ui/` chỉ file có "login" trong
  path — chỉ lấy file **có thật** trong cây.

## 3. Số liệu chạy thật (trong `sample-output/`)

| Chạy | Kết quả |
|---|---|
| `make_manifest` cây loose | **92.666 mục** (89.203 file + 3.463 thư mục), tổng 5.235,5 MB, manifest **5,80 MB**, 2,14 s |
| `verify_manifest` cây loose | **KHỚP HOÀN TOÀN 92.666/92.666** (size + version), ~2,5 s cả quét lại |
| `make_manifest` Client_Original | 208 mục (196 file + 12 thư mục), 192,4 MB, manifest 12.331 byte, 0,01 s |
| `verify_manifest` Client_Original | **KHỚP HOÀN TOÀN 208/208** |
| `make_hotlist --seed` cây loose | 1.309 mục, đều loại 1, hotlist 71.234 byte (cây loose không có `data/font.pak` nên mục đó vắng — đúng quy ước "chỉ lấy file có thật") |
| `make_hotlist` từ `sample-access.log` (nhật ký mẫu tự chế, 14 dòng hợp lệ, 6 dòng có offset) | 9 mục: 5 nguyên file + 4 pak, tổng 17 trang pak; maps.pak ra đúng `[[0,4],[320,327]]` từ các offset đã ghi |
| `tests/test_hotlist.py` | **ALL TESTS PASSED — 12/12 ca**: trang ở biên (đúng 1 trang, bắc 2 trang, length 0), offset 100000/dài 50000 → trang 6–9, gộp khoảng, khử trùng lặp giữ thứ tự, dòng lỗi bị đếm `bad` không làm sập tool |

Đối chiếu quy mô với FS Seaweed: họ 74.230 mục / manifest ~4,85 MB; của mình
92.666 mục / 5,80 MB — cùng cỡ, định dạng tương thích về cấu trúc.

Ghi nhận thêm: tên file không phải UTF-8 phải thay U+FFFD: **0 mục** trên cả
hai cây (các tên hiển thị mojibake trên đĩa thực ra là byte UTF-8 hợp lệ —
mojibake nằm ở tầng hiển thị, không phải ở byte tên file).

## 4. Phần chưa làm / giới hạn

- **Chưa có hotlist thật**: hotlist đúng nghĩa phải sinh từ nhật ký của một
  phiên chơi thật (đăng nhập → vào world → đi map), mà bản web chưa chạy được
  end-to-end và phía JS (`ptw_js_fetch_file`/`ptw_js_read_range` của vỏ web)
  chưa ghi nhật ký theo hợp đồng ở mục 2. Hiện có: seed 1.309 mục + pipeline
  từ nhật ký đã test bằng nhật ký mẫu tự chế. Khi vỏ web nối xong, chỉ cần
  chạy lại `make_hotlist.py access.log` là có hotlist thật — không phải sửa tool.
- **Cây loose hiện là cây làm việc, chưa phải cây phát hành**: nó chứa cả
  `Snapshot/*.jpg` (ảnh người dùng chụp, ~1,2 MB/bức) và các file `.flag`,
  `.csv`, `.jsonl` chẩn đoán — tất cả đều vào manifest nếu không loại.
  Trước khi đưa lên web cần đóng gói cây sạch riêng (README đã ghi, ví dụ
  `--exclude-dir Snapshot`); việc đóng gói đó không thuộc bước này.
- **Chưa kiểm chứng serve Range trên server thật**: README ghi cấu hình mẫu
  Caddy/nginx (cả hai hỗ trợ Range cho file tĩnh theo mặc định) và lệnh curl
  kiểm tra 206, nhưng chưa dựng server để chạy lệnh đó — phần này thuộc bước
  dựng vỏ web/hosting.
- Manifest là JSON thuần không nén khi truyền — FS Seaweed cũng dùng JSON
  (~4,85 MB); khi serve thật nên bật gzip/br ở Caddy/nginx (manifest toàn
  text, nén rất tốt), chưa đo tỉ lệ nén ở bước này.
- Chưa xử lý cây mobile (`/game-m/` + manifest `-m` của FS Seaweed): nếu làm
  biến thể mobile sau này, chạy lại cùng tool trên cây mobile là đủ, không
  cần tool riêng.

## 5. Cách chạy lại

```bash
cd web-port/step5-manifest
python3 tools/make_manifest.py <cay-client> -o sample-output/game-manifest.json
python3 tools/verify_manifest.py <cay-client> sample-output/game-manifest.json
python3 tools/make_hotlist.py --seed --root <cay-client> -o sample-output/hotlist-seed.json
python3 tools/make_hotlist.py sample-output/sample-access.log -o sample-output/hotlist-from-log.json
python3 tests/test_hotlist.py
```
