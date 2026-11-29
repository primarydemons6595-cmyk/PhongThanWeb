# Tool manifest + hotlist — bước 5 port Web Phong Thần

Ba tool Python, chỉ thư viện chuẩn, không sửa dữ liệu nguồn (chỉ đọc cây):

| Tool | Việc |
|---|---|
| `make_manifest.py` | Quét cây dữ liệu client → `game-manifest.json` |
| `make_hotlist.py` | Nhật ký truy cập (hoặc seed) → `game-hotlist.json` |
| `verify_manifest.py` | Kiểm tra lại manifest đối chiếu cây thật |

## 1. Định dạng manifest

JSON là một mảng các mục `[path, size, version]`:

```json
[["Font/",0],["Font/16.fnt",14580,"1oxiugg"],["data/maps.pak",55328768,"ab12cd"]]
```

- `path`: tương đối từ gốc cây dữ liệu, dùng `/`, giữ nguyên hoa/thường.
  Thư mục có mục riêng, path kết thúc `/`, chỉ 2 phần tử `[path, 0]`.
- `size`: byte. `version` (chỉ với file): chuỗi base36 ngắn suy từ size+mtime:

  ```
  h = (size * 2654435761 + int(mtime) * 40503) mod 2^32
  version = base36(h)
  ```

  Client dùng `size.version` làm khoá cache IndexedDB (như FS Seaweed):
  file đổi nội dung (size hoặc mtime đổi) → version đổi → tải lại.
- Sắp xếp ổn định theo path tăng dần.
- Loại trừ mặc định (basename, fnmatch, không phân biệt hoa/thường):
  `*.exe *.exe.* *.dll *.dll.* *.log *.tmp *.bak *.old *~ .ds_store thumbs.db`
  — file chạy/thư viện Windows và rác backup không bao giờ lên web.
  Cộng thêm bằng `--exclude`, loại cả thư mục bằng `--exclude-dir`,
  tắt mặc định bằng `--no-default-excludes` (không khuyến nghị).

```bash
python3 make_manifest.py /duong/dan/Client -o game-manifest.json
python3 verify_manifest.py /duong/dan/Client game-manifest.json   # thoát 0 = khớp hoàn toàn
```

Lưu ý: cây dữ liệu đưa lên web nên là cây **sạch** (bản đóng gói cho người
chơi), không phải cây làm việc — ví dụ cây loose trong máy hiện chứa cả
`Snapshot/*.jpg` (ảnh chụp của người dùng) và chúng sẽ vào manifest nếu không
loại (`--exclude-dir Snapshot`).

## 2. Định dạng hotlist

JSON mảng các mục `[path, loai, [[trang_dau, trang_cuoi], ...]]` theo
**thứ tự lần đầu cần**:

```json
[["config.ini",1,[]],["data/maps.pak",0,[[0,42]]],["data/sound.pak",0,[[0,0],[598,598]]]]
```

- `loai 1`: prefetch nguyên file.
- `loai 0`: file .pak — prefetch các **trang 16 KB** liệt kê, trang được gộp
  thành khoảng liên tục `[đầu, cuối]` (kể cả hai đầu). Client tải từng trang
  bằng HTTP Range: trang `p` = `Range: bytes=p*16384-(p+1)*16384-1`.

## 3. Hợp đồng nhật ký truy cập (phía JS phải ghi đúng định dạng này)

Khi vỏ web (bước 2/3) được nối thật, các import JS của game —
`ptw_js_fetch_file` (đọc nguyên file) và `ptw_js_read_range` (đọc đoạn byte
trong pak) — phải ghi một dòng vào nhật ký mỗi lần game đọc dữ liệu, theo
thứ tự thời gian:

```
path
path<TAB>offset<TAB>length
```

- Dạng 1 khi chỉ biết file được mở (fetch nguyên file, hoặc mở pak).
- Dạng 2 khi biết đoạn byte đã đọc: `offset`/`length` là byte trong file pak.
  Đây là dạng bắt buộc phải có để hotlist tính được trang cho pak; nếu JS chỉ
  ghi dạng 1 cho pak, hotlist chỉ biết trang 0 và prefetch sẽ thiếu trang.
- Dòng trống và dòng bắt đầu `#` bị bỏ qua. Path dùng `/`, giữ hoa/thường
  như trong manifest.

Sinh hotlist:

```bash
# từ nhật ký một (hoặc nhiều) phiên chơi thật
python3 make_hotlist.py access.log -o game-hotlist.json

# chưa có phiên chơi thật: hotlist hạt giống từ các file khởi động có thật
python3 make_hotlist.py --seed --root /duong/dan/Client -o game-hotlist.json
```

Quy ước suy luận của tool: khử trùng lặp theo path, giữ thứ tự lần đầu;
các lần đọc sau vẫn cộng trang mới cho pak. Dòng chỉ có path trên pak →
trang 0; trên file thường → nguyên file.

## 4. Serve tĩnh — bắt buộc hỗ trợ HTTP Range cho .pak

Client đọc pak bằng HTTP Range từng trang 16 KB, nên server tĩnh **phải**
trả `206 Partial Content` + `Accept-Ranges: bytes`. Cả Caddy và nginx đều
hỗ trợ sẵn cho file tĩnh — chỉ cần đừng chặn header `Range` ở proxy trung gian.

Caddy (khớp bố cục bước 3: Caddy kết thúc TLS + proxy `/tcp` cho relay):

```caddyfile
choi.example.fun {
    root * /srv/phongthan-web
    file_server
    # /game-manifest và /game-hotlist đặt tại gốc site, dữ liệu dưới /game/
    handle_path /game/* {
        root * /srv/phongthan-client-data
        file_server
    }
}
```

nginx:

```nginx
location /game/ {
    alias /srv/phongthan-client-data/;
    # Range cho file tĩnh là mặc định của nginx (Accept-Ranges: bytes);
    # không cần cấu hình thêm, chỉ tránh proxy_pass qua tầng không chuyển Range.
}
```

Kiểm tra nhanh sau khi dựng: `curl -r 0-16383 -o /dev/null -w '%{http_code}\n' https://<site>/game/data/maps.pak`
phải trả `206`.

## 5. Đầu ra mẫu đã chạy thật

Xem `../sample-output/` và `../REPORT.md`: manifest 92.666 mục / 5,80 MB từ
cây loose thật (92.666/92.666 verify khớp), hotlist seed 1.309 mục, hotlist
từ nhật ký mẫu, và test `../tests/test_hotlist.py` (12 ca, ALL TESTS PASSED).
