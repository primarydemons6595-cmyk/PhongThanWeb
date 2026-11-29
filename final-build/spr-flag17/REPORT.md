# Cờ nén 17 (.spr trong update.pak) — ĐÃ GIẢI XONG

Ngày: 2026-11-29 (tối). Làm trong lúc chờ anh test bản web v1 — không đụng gì tới
bản v1 đã giao, chỉ chuẩn bị sẵn cho v2.

## Kết luận ngắn

- Cờ 17 = `0x11` = `TYPE_FRAME (0x10) | TYPE_UCL (0x01)` theo enum
  `XPACK_METHOD` trong `Sources/Engine/Src/XPackFile.cpp:56-59` (source của
  chính anh). Không phải codec lạ, không phải mã hoá.
- Đã trích xuất thành công **1.638/1.638 mục cờ 17** từ `update.pak` (1.420),
  `update1.pak` (212), `update0_164-164.pak` (1), `update0_164-165.pak` (5)
  thành **1.424 file .spr duy nhất** (211 hash trùng giữa update.pak và
  update1.pak, nội dung giải ra giống hệt nhau).
- Mọi file xuất ra đều pass kiểm tra `KSprIsLegacyIndexedBlob`
  (header + palette + bảng frame + RLE từng frame) — tức loader loose của
  engine đọc được, không phải đoán mò.

## Định dạng đã tìm ra (đối chiếu source engine)

Bảng frame trong file lưu KHÔNG phải `SPROFFS` (offset/length) mà là
`XPackSprFrameInfo { long lCompressSize; long lSize }` (`XPackFile.cpp:66`).
Các frame nằm nối tiếp nhau sau bảng:

- `lSize >= 0`: frame là một luồng UCL (codec aPLib-variant trong
  `kpack_tool.py`, chính là luồng engine đưa vào
  `ucl_nrv2b_decompress_safe_8`), dài `lCompressSize` byte, giải ra `lSize` byte.
- `lSize < 0`: frame lưu RAW, dài `lCompressSize == -lSize` byte.
- File dựng lại = header + palette + bảng viết lại theo offset giải nén
  (cộng dồn) + dữ liệu frame đã giải. Bảng gốc giữ lại sẽ làm loader loose
  đọc sai (Length âm thành số unsigned khổng lồ) — đã sửa trong extractor.

Bằng chứng đã kiểm: frame giải ra có header khớp đúng W/H của sprite, RLE
hợp lệ theo `KSpriteValidation.h`; với mục 1 frame thì
`data_start + lCompressSize == stored` và `data_start + lSize == index size`.

## Phân loại kết quả (`out/manifest.csv`)

| mode | số lượng | nghĩa |
|---|---|---|
| `frame-ucl` | 1.547 | frame nén UCL, giải xong |
| `raw` | 79 | frame lưu thô (`lSize < 0`) |
| `frame-ucl+palettes` | 12 | như trên, cộng lưu ý dưới |

Lưu ý chưa giải thích hết (ghi rõ, không giấu): 12 mục có
`SPRHEAD.Reserved[0] == 4` thì index size lớn hơn file dựng lại đúng
3.072 byte (= 4 palette 256 màu × 768). 3.072 byte này không có trong dữ
liệu lưu trữ, và code `TYPE_FRAME` của engine (`GetSprHeader` /
`GetSprFrame`) không bao giờ đọc tới — nó chỉ dùng bảng frame. File dựng
lại vẫn pass validation đầy đủ, nên cứ dùng, nhưng nếu sau này thấy sprite
đó thiếu màu thì đây là manh mối đầu tiên.

## Đối chiếu với cây loose (để đóng gói v2)

- 107/1.420 mục của update.pak trùng tên file loose đã có; trong đó 105
  file giải ra **giống hệt byte** với bản loose (pak chỉ sao lại), còn 2
  file là bản patch mới hơn, cần chép đè khi đóng v2:
  - `spr/npcres/passerby/NpcS_passerby206.spr` (loose 11.349 → patch 16.865 byte)
  - `spr/npcres/passerby/npcs_passerby200.spr` (cùng 33.640 byte, nội dung khác)
- 1.313 mục còn lại không tra được tên từ namelist hiện có (1.222 dòng),
  manifest mẫu, hay grep tham chiếu `.spr` trong cây loose (10.840 tham
  chiếu, 20.288 file `.spr` loose đã quét). Muốn đặt đúng đường dẫn thì
  cần harvest tên thêm; nếu không, đặt theo tên hash
  (`<hash08x>.spr`, giống các file `spr/pt_login/*.spr` đã có trong gói v1)
  và để phía đóng gói v2 xác nhận loader loose có resolve theo hash không.

## Liên quan tới bản web v1

- Gói v1 chạy chế độ loose-only (`loose_only.flag`, `dist/data` không có
  file `.pak` nào), nên các `.spr` chỉ có trong update.pak là thiếu thật
  khi vào thế giới — đúng như REPORT.md cuối v1 đã ghi.
- Nhưng code wasm đã có sẵn đường xử lý `TYPE_FRAME` (cùng file
  `XPackFile.cpp` trên, chỉ shim IO qua `ptw_js_read_range`), nên nếu v2
  phục vụ cả `update.pak` qua HTTP Range thì engine tự đọc được; còn nếu
  v2 vẫn loose-only thì dùng các file `.spr` đã trích ở đây.
- Con số "88 file .spr" trong REPORT.md v1: không truy được nguồn đếm
  (không khớp 1.420 mục cờ 17, cũng không khớp số file thiếu trong
  manifest v1 — manifest v1 đủ 7.792/7.792 file). Có thể đó là số file
  client thử nạp trong một phiên test nào đó. Không dùng con số 88 làm
  chuẩn nữa; chuẩn là 1.638 mục đã trích xong ở đây.

## File trong thư mục này

- `extract_flag17.py` — extractor (đọc pak → `.spr` loose + `manifest.csv`).
- `out/` — 1.424 file `.spr` đã dựng lại (tên theo hash) + `manifest.csv`
  (hash, pak, size, stored, frames, W×H, mode, status, path nếu tra được).
- `REPORT.md` — file này.

Chạy lại: `python3 extract_flag17.py <pak...> -o out` (cần
`kpack_tool.py` ở `~/workspace/custom-skills/local-kpack-tools/bin/`).
