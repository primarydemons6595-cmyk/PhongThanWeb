# Báo cáo asm-v1 — Dịch `__asm` x86 sang C thuần (bước 1 port Web/Emscripten)

Ngày: 2026-11-28. Source: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Sao lưu gốc: `~/workspace/phong-than-offline/web-port/asm-v1/backup/` (17 file, giữ nguyên cấu trúc đường dẫn; 2 file ucl không đổi nên bản sao trùng bản hiện tại).
Không commit, không push, không sửa file ngoài phạm vi.

## Cách làm (áp dụng thống nhất)

- Mọi bản C nằm trong `#if defined(__EMSCRIPTEN__) ... #else ... #endif`, **code asm gốc giữ nguyên 100% trong nhánh `#else`** → build VC6/Windows không đổi hành vi (đã chứng minh, xem mục Kiểm chứng).
- File đã có sẵn cấu trúc `#ifdef WIN32 / asm / #else / C / #endif` (KMemBase, KStrBase) thì bọc thêm nhánh Emscripten ở ngoài, không đụng hai nhánh cũ.
- Các blitter lớn dùng **hàm helper static** đặt ở đầu file trong guard `__EMSCRIPTEN__`, thân hàm chỉ thay khối asm bằng một lời gọi helper — ít xâm lấn nhất.
- Mô hình giải mã sprite/font dùng chung, suy ra từ asm: sprite là **RLE theo từng dòng** — mỗi dòng gồm các cặp byte (độ dài run, cờ/giá trị alpha); run có dữ liệu thì tiếp theo là các byte chỉ số palette; tổng độ dài các run của một dòng đúng bằng chiều rộng sprite. Run cắt ngang biên clip được xử lý bằng giao khoảng [left, left+width) — tương đương máy trạng thái asm (kể cả phần run thừa carried-over, vì nó chỉ xảy ra trong nội bộ một dòng).

## Bảng từng file

| File | Số chỗ `__asm` (grep) | Sống / đã dịch | Chưa dịch | Ghi chú |
|---|---|---|---|---|
| Engine/Src/KCanvas.cpp | 6 | 1/1 (`__asm emms` trong `__except` → guard bỏ qua; emms chỉ xoá trạng thái MMX, bản C không tạo trạng thái MMX) | 0 | 5 chỗ còn lại nằm trong khối comment `/* */` hoặc `//` (FillCanvas, UpdateBackBuffer, UpdateFrontBuffer) — không phải code sống, để nguyên |
| Engine/Src/KDrawBase.cpp | 5 | 5/5 | 0 | g_DrawPixel (clip + ghi WORD), g_DrawPixelAlpha, g_Clear (fill), g_DotClear (ô bàn cờ: (cột+dòng) chẵn), g_ClearAlpha. Công thức blend packed: `dst*alpha + src*(32-alpha)`, dịch `sar` 5, mask32, đóng gói 2 nửa |
| Engine/Src/KDrawSprite.cpp | 4 | 3/3 sống | 0 | g_DrawSprite (copy palette), g_DrawSpriteMixColor (`src*nAlpha + color*(32-nAlpha)`), g_DrawSpriteWithColor. 1 chỗ trong `g_DrawSprite_OLD` đã comment — để nguyên |
| Engine/Src/KDrawSpriteAlpha.cpp | 4 | 3/3 sống | 0 | g_DrawSpriteAlpha (alpha≥255 copy thẳng; còn lại blend "hiệu" `((src-dst)*a>>5)+dst`, a=alpha>>3, `shr` logic), bản nExAlpha, g_DrawSprite3LevelAlpha (alpha≥200 copy; còn lại `(src+3*dst)/4`). 1 chỗ trong bản OLD đã comment |
| Engine/Src/KDrawBitmap16.cpp | 4 | 3/3 sống | 0 | Cả 3 hàm ( thường / mmx / win) đều là copy theo dòng; bản win là bitmap bottom-up (đi ngược dòng nguồn). 1 chỗ trong bản OLD đã comment |
| Engine/Src/KDrawBitmap.cpp | 1 | 1/1 | 0 | Copy qua palette: `dst = palette[srcByte]` |
| Engine/Src/KDrawFont.cpp | 3 | 3/3 | 0 | Format font: mỗi byte = run, 5 bit thấp = độ dài, 3 bit cao = mức alpha. g_DrawFont: alpha hiệu dụng `(nAlpha*(mức*4))>>5`; g_DrawFontSolid: dùng thẳng nAlpha; g_DrawFontWithBorder: mức 7 = màu chữ, mức 1..6 = màu viền (trường m_nAlpha bị dùng lại làm màu viền) |
| Engine/Src/KDrawDotFont.cpp | 1 | 1/1 | 0 | Như g_DrawFont nhưng nAlpha đã đổi dấu sẵn ở prologue (`32-(alpha&0x1f)`) |
| Engine/Src/KDrawFade.cpp | 1 | 1/1 | 0 | Xử lý theo DWORD (2 pixel): nửa mask1 `imul` trước `shr`, nửa mask2 `shr` trước `imul` (chống tràn) — giữ đúng thứ tự asm. **Pixel cuối lẻ không được xử lý, giống asm** |
| Engine/Src/KColors.cpp | 7 | 7/7 | 0 | Xem cảnh báo về mask 0x0031 ở mục Rủi ro |
| Engine/Src/KMemBase.cpp | 8 | 8/8 | 0 | Đã có nhánh C dự phòng từ trước, nhưng **2 nhánh dự phòng cũ bị sai** (xem Rủi ro) nên nhánh Emscripten viết riêng đúng asm: g_MemFill(WORD) — dwLen đếm số WORD; g_MemFill(DWORD) — dwLen đếm số DWORD; g_MemXore — chỉ xor các dword đủ 4 byte |
| Engine/Src/KStrBase.cpp | 6 | 6/6 | 0 | g_StrCpyLen dịch đúng biên asm: nMaxLen≤0 không ghi gì, =1 chỉ ghi NUL, >1 chép tối đa nMaxLen-1 ký tự + NUL (khác `strncpy` ở chỗ không đệm 0 thừa) |
| Engine/Src/ucl/ucl_util.h | 2 | 0 cần dịch | 0 sống | Cả 2 khối nằm trong `#if 0` và guard `__GNUC__ && __i386__` — code chết, clang/wasm không bao giờ biên dịch tới. Không sửa |
| Engine/Src/ucl/ucl_swd.ch | 3 | 0 cần dịch | 0 sống | Khai báo biến thanh ghi `__asm__("%edi")` nằm trong `#if 0 && defined(__GNUC__) && defined(__i386__)`, nhánh `#else` đã là C thuần. Không sửa |
| Represent/iRepresent/Image/ImageOperation.cpp | 4 | 4/4 | 0 | RIO_CopySprToBuffer (copy), RIO_CopySprToBufferAlpha (blend `(src*a+dst*(32-a))>>5` — macro của file này khác bản Engine: dùng `shr` logic và công thức trực tiếp, đã dịch đúng theo file), RIO_CopyBitmap16ToBuffer (copy dòng), RIO_CopySprToBuffer3LevelAlpha (ngưỡng 200, `(src+3*dst)/4`) |
| Represent/iRepresent/Font/KFontRes.cpp | 1 | 1/1 | 0 | KFontRes::Update: mức 7 → 0xffff; có viền: mức 0 → 0x0000, mức 1..6 → 0xefff; không viền: mức ≠7 → 0x0000 |
| MultiServer/Common/KSG_EncodeDecode.cpp | 28 (dòng đơn, 1 hàm) | 1/1 hàm | 0 | `KSG_DecodeEncode_ASM`: nhánh Emscripten gọi thẳng `KSG_DecodeEncode()` — bản C sinh đôi có sẵn trong cùng file; đã test tương đương 200 ca ngẫu nhiên với bản chép tay từ asm |

**Tổng kết: 48 khối/hàm asm sống đã dịch, 0 khối sống chưa dịch.** Phần `__asm` còn lại trong phạm vi đều là code chết (comment hoặc `#if 0`).

## Những chỗ dịch trung thực cả "lỗi"/điểm lạ của bản gốc (cố ý giữ, cần anh biết)

1. **g_DrawSpriteAlpha(..., nExAlpha) không nhất quán trong asm gốc:** chỉ nhánh *không cắt biên* (left==0 và right==0) mới nhân alpha run với nExAlpha (`(nExAlpha*alpha)>>5`); các nhánh cắt trái/phải dùng **alpha thô** (>>3). Bản C tái hiện đúng như vậy, có comment ghi rõ. Nếu đây là bug gốc và anh muốn sửa cho nhất quán thì đó là thay đổi hành vi, nên tách riêng, không gộp vào bước dịch này.
2. **g_DrawSpriteWithColor:** lệnh đọc palette trong asm bị comment out (`// mov dx, [ebx + eax * 2]`, thay bằng `xor edx,edx`) ở **cả 5 đoạn** → hạng tử nguồn = 0, hàm chỉ ghi `color*(32-nAlpha)>>5`. Bản C giữ đúng; palette vẫn được "tiêu thụ" như asm.
3. **KColors dùng mask lạ:** g_Red `and 0x0031`, g_Green `0x0031` rồi `0x0071`, g_Blue `0x0031` — đã kiểm tra byte gốc trong file, đúng là như vậy (không phải lỗi đọc). Bản C giữ nguyên từng mask và thứ tự rẽ nhánh theo `Mask16 == 0xffff`. Rất giống bug gốc (mask đúng phải là 0x001f/0x003f/0x007f kiểu), nhưng dịch trung thực; muốn sửa thì tách riêng.
4. **Hai nhánh C dự phòng cũ trong KMemBase sai khác asm** (g_MemFill WORD/DWORD dùng `memset` theo byte — sai cả độ dài lẫn mẫu fill). Nhánh VC6 (`WIN32`) và nhánh `#else` cũ **không bị đụng**; chỉ nhánh Emscripten mới dùng bản đúng. Nếu sau này port Linux dùng nhánh `#else` cũ thì sẽ vấp đúng chỗ này.

## Kiểm chứng đã làm

1. **Cân bằng tiền xử lý:** đếm `#if/#ifdef/#ifndef` vs `#endif` cho 15 file đã sửa — cân bằng, độ sâu cuối = 0.
2. **Mô phỏng chọn nhánh Emscripten** (script tự viết: định nghĩa `__EMSCRIPTEN__`, không định nghĩa `WIN32`, strip comment trước khi đếm): cả 15 file **không còn `__asm` nào** trong phần code sống.
3. **Mô phỏng chọn nhánh WIN32** (định nghĩa `WIN32`, không `__EMSCRIPTEN__`): phần code được chọn ở cả 15 file **giống hệt bản gốc** (sau strip comment) — bằng chứng build VC6 không đổi.
4. **Test độc lập** (`web-port/asm-v1/tests/`, biên dịch g++ -std=c++11, chạy thật):
   - `test_helpers` — trích nguyên văn 4 helper từ source đã sửa (sprite, sprite alpha, font, RIO): **20/20 đạt**. Gồm: copy thẳng, run trong suốt bị bỏ qua, cắt biên trên/trái/phải với run cắt ngang biên, alpha blend so với tính tay theo kênh, alpha 255 copy thẳng, 3-level `(src+3dst)/4`, AlphaEx cả 2 nhánh (có/không cắt biên), MixColor, WithColor, font blend theo run, font viền, font bị cắt trái thì không vẽ.
   - `test_branches` — trích nguyên văn các nhánh C của KColors/KMemBase/KStrBase/KDrawFade + bản C sinh đôi KSG: **24/24 đạt**, gồm test đếm WORD/DWORD của MemFill, biên StrCpyLen (0/1/5), MemXore chỉ xor dword đủ, Fade với chiều rộng lẻ (pixel cuối giữ nguyên), và **KSG: 200 ca ngẫu nhiên, dữ liệu + khoá sau mã hoá giống hệt giữa bản C và bản chép tay từ asm**.
5. Chưa biên dịch được toàn bộ Engine bằng Emscripten ở bước này (đúng phạm vi: bước 1 chỉ xử lý asm; các chặn khác như `__try/__except` SEH trong KCanvas.cpp, DirectDraw, Winsock thuộc các bước sau trong thứ tự đã đề xuất). Các điểm gọi helper đã được soi tay theo đúng tên/kiểu biến cục bộ của từng prologue.

## Rủi ro còn lại

- **Dữ liệu RLE/font hỏng hoặc lạ:** asm gốc có hành vi không xác định với run có độ dài 0 kèm alpha (lệnh `loop` của x86 chạy gần 2^32 vòng) hoặc tổng run vượt chiều rộng dòng. Bản C coi như không vẽ/chép thêm trong các trường hợp đó. Với dữ liệu game hợp lệ (đã qua KSpriteDrawValidation) hai bên tương đương.
- **Tràn số trong blend packed:** các công thức giữ đúng phép dịch của asm (`sar` số học ở Engine/font, `shr` logic ở RIO/Alpha/AlphaEx) và phép nhân 32-bit wrap — đã giữ qua kiểu `int`/`DWORD` tương ứng, nhưng chưa test bằng bản build wasm thật (long trên wasm là 32-bit như Win32; trên Linux 64-bit khi test đã tránh phụ thuộc điều này bằng cast `int`).
- **KDrawDotFont** dùng `pCanvas->m_pCanvas`/`m_nPitch` — trong KCanvas.h hiện tại hai thành viên này đang bị comment out; đó là tình trạng có sẵn của source (không do bước này gây ra), cần xử lý ở bước shim KWin32/canvas sau.
- KSG_EncodeDecode.cpp còn `#include "stdafx.h"` (windows.h) — thuộc bước shim sau, không thuộc phạm vi asm.
