# Báo cáo asm2 — Dịch nốt các khối `__asm`/`_asm` x86 còn sót (port Web Phong Thần)

Ngày: 2026-11-29. Source thật: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Backup gốc: `~/workspace/phong-than-offline/web-port/final-build/backup-asm2/` (5 file, giữ cấu trúc đường dẫn tương đối từ `PhongThanSource`, gồm cả Macro.h dù không sửa).
Khuôn theo đúng asm-v1: bản C trong `#if defined(__EMSCRIPTEN__) ... #else ... #endif`, asm gốc giữ nguyên 100% trong `#else`. Không commit/push. Không đụng file ngoài phạm vi.

## File đã sửa (4 file, 7 khối asm)

### 1. `Sources/Engine/Src/KSprite.cpp` — `KSprite::GetPixelAlpha` (1 khối)
### 2. `Sources/Engine/Src/KImageRes.cpp` — `ImageResSpr::GetPixelAlpha` (1 khối)
### 3. `Sources/Represent/Represent2/KImageStore2.cpp` — `KImageStore2::GetImagePixelAlpha` (1 khối)

Ba khối trên là **cùng một thuật toán** (chỉ khác tên biến: `x/y/nAlpha` vs `nX/nY/nRet`), dịch chung một bản C:

- Đi bộ RLE sprite từ đầu frame: mỗi "block" gồm 1 byte độ dài run + 1 byte alpha; nếu alpha != 0 thì bỏ qua thêm `run` byte dữ liệu pixel đi kèm; block trong suốt (alpha == 0) không có dữ liệu đi kèm.
- Bỏ qua `y` dòng đầu (tham số `y` đã `++` trước khối asm): mỗi dòng trừ dần `nNumPixels` (chiều rộng) theo từng run cho tới khi <= 0.
- Ở dòng cuối: trừ dần `x`, lấy alpha của block mà tại đó số đếm <= 0.
- **Ngữ nghĩa biên giữ đúng asm**: cả hai vòng đều là do-while kiểu `sub/jg` — block luôn được xử lý ít nhất 1 lần trước khi kiểm tra số đếm. Hệ quả (điểm lạ của gốc, giữ nguyên): ở dòng cuối số đếm bắt đầu bằng đúng `x`, nên pixel nằm **đúng biên run** (x bằng tổng run tích luỹ) sẽ nhận alpha của block *trước*, không phải block chứa nó. Đã kiểm chứng bằng test (xem dưới).

### 4. `Sources/Engine/Src/KPalette.cpp` — 4 khối

- `g_Pal24ToPal16`, nhánh RGB_565: `pal16 = ((R>>3)<<11) | ((G>>2)<<5) | (B>>3)`, vòng lặp chạy đúng `nColors` lần (asm `dec ecx/jg`, đã có guard `nColors > 0` ở ngoài).
- `g_Pal24ToPal16`, nhánh RGB_555: `pal16 = ((R>>3)<<10) | ((G>>3)<<5) | (B>>3)`.
- `g_Pal16ToPal24`, nhánh RGB_565: asm dùng mask `0xF81F` tách R/B, phần dư là G; kết quả `R = R5<<3`, `G = G6<<2`, `B = B5<<3` (không nhân bản bit thấp — giữ đúng gốc).
- `g_Pal16ToPal24`, nhánh RGB_555: **điểm lạ của gốc, dịch trung thực** — mask tách là `0x7C14` (không phải `0x7C1F`), nên: `R = R5<<3`; `G = (G5<<3) | ((B & 0x08) >> 2)` (green "nhiễm" 1 bit từ bit 3 của blue, do phép `sub`/`shr` trên phần dư); `B = (B & 0x14) << 3` (blue chỉ dựng lại từ bit 2 và bit 4 của chính nó). Đã đối chiếu từng lệnh asm (mov/shl/shr/sub/add, ghi word tại `[edi-2]`) và có comment ghi rõ trong code. Muốn sửa thành hành vi "đúng chuẩn 555" thì tách riêng, không gộp vào bước dịch này — giống quy ước asm-v1 với mask lạ của KColors.

## Macro.h — KHÔNG sửa (có bằng chứng)

`Sources/MultiServer/Common/Macro.h` dòng 34/38: `_asm{ int 0x03 }` chỉ nằm trong định nghĩa `ASSERT`/`VERIFY` thuộc nhánh `#ifdef _DEBUG` (dòng 29–51). Nhánh `#else` (không debug) định nghĩa `ASSERT(x)` rỗng và `VERIFY(x)` = `x`. Bằng chứng nhánh web không chọn tới:

1. Cờ build hiện tại (`compile_all.sh`: `-D_STANDALONE -DPHONGTHAN_USE_MD5_PASSWORD`, cộng `ptweb_compat.h`) **không định nghĩa `_DEBUG`** — kiểm tra `em++ -dM -E` với đúng cờ build: 0 kết quả cho `_DEBUG`; grep trong `stubs/` cũng không có.
2. Probe biên dịch một TU `#include "Macro.h"` + dùng `ASSERT`/`VERIFY` bằng đúng cờ build: **biên dịch sạch**.
3. Đối chứng: cùng probe thêm `-D_DEBUG` thì lỗi ngay tại hai chỗ `_asm` ("unsupported architecture 'wasm32' for MS-style inline assembly") — tức `_asm` chỉ "sống" khi `_DEBUG` bật, mà build web không bao giờ bật.
4. Thực tế build: `Macro.cpp` (TU include Macro.h) đã biên dịch thành `.o` thành công trong build hiện tại (status SKIP vì .o còn mới); `IniFile.cpp` (cũng include Macro.h) lỗi nhưng toàn bộ là thiếu stub Win32 API (`wsprintf`, `WritePrivateProfileString`), không lỗi nào liên quan `_asm`/ASSERT.

Lưu ý cho tương lai: nếu sau này có cấu hình build web nào bật `_DEBUG` thì hai macro này sẽ vỡ — khi đó mới cần bọc guard cho Emscripten. Hiện tại không sửa để tránh đụng file ngoài nhu cầu.

## Kiểm chứng

1. **Diff với backup**: cả 4 file sửa đều là **chèn thuần** — 0 dòng gốc bị sửa/xoá; số dòng chèn thêm: KSprite.cpp +36, KPalette.cpp +46, KImageRes.cpp +36, KImageStore2.cpp +36. Macro.h giống hệt backup (`cmp` không khác).
2. **Mô phỏng chọn nhánh** (strip comment + đánh giá tiền xử lý): chọn WIN32 → nội dung cả 4 file **giống hệt bản gốc**; chọn `__EMSCRIPTEN__` → **0** khối `_asm`/`__asm` sống còn lại. Cân bằng `#if/#endif`: KSprite 1/1, KPalette 4/4, KImageRes 1/1, KImageStore2 1/1.
3. **Biên dịch `em++ -fsyntax-only`** trên source thật, đúng cờ của `compile_all.sh` (include path đổi sang cây source thật thay cho bản sao build-src):
   - `KSprite.cpp`: **0 lỗi**.
   - `KPalette.cpp`: **0 lỗi**.
   - `KImageRes.cpp`: còn 6 lỗi, tất cả nằm ngoài vùng chèn (dòng 225, 264, 270, 274×2, 288; vùng chèn ở dòng 325–397 sạch hoàn toàn khi chạy `-ferror-limit=50`). Các lỗi này **có sẵn ở bản gốc** (biên dịch backup cho cùng tập lỗi): gán con trỏ vào `unsigned char`, `delete` sai kiểu, và `KPakList` của source thật không có `Search`/`getPackFile`/`ZSPRPackFile` như code mong đợi — thuộc phạm vi shim/tương thích header, không thuộc khối asm.
   - `KImageStore2.cpp`: còn 2 lỗi ngoài vùng chèn (dòng 11: `#include <crtdbg.h.>` — lỗi typo có sẵn trong gốc; dòng 588: `MEMORYSTATUS` chưa có stub). Đối chứng bản gốc có 3 lỗi, trong đó lỗi tại dòng 465 chính là khối `_asm` ("unsupported architecture 'wasm32'...") — **bản đã sửa loại bỏ đúng lỗi đó**, vùng chèn 465–538 sạch.
4. **Test độc lập** (`tests-asm2/test_asm2.cpp`, trích nguyên văn các nhánh C đã chèn; g++ -std=c++11, chạy thật): **140.016/140.016 đạt**, gồm:
   - GetPixelAlpha: 9 ca tay (block trong suốt alpha=0 không dữ liệu đi kèm, block đặc, điểm ở dòng 0/dòng giữa/dòng cuối, ca biên run khớp quirk asm) + 3.000 sprite ngẫu nhiên × 20 điểm hỏi = 60.000 ca so với mô phỏng thanh ghi của asm gốc — khớp 100%.
   - KPalette: 20.000 màu ngẫu nhiên × 4 hàm, so với mô phỏng từng lệnh asm (gồm cả quirk mask `0x7C14` của nhánh 555) + test số vòng lặp với 7 màu liên tiếp — khớp 100%.

## Còn lại / ngoài phạm vi

- Hai lỗi có sẵn nêu trên ở KImageRes.cpp và KImageStore2.cpp (header `KPakList` lệch với code, typo `crtdbg.h.`, stub `MEMORYSTATUS`) không thuộc khối asm, không sửa theo đúng phạm vi; bản sao build-src của build hiện tại có thể đã có vá riêng cho một số chỗ này.
- Việc sửa nằm trên **source thật**; `compile_all.sh` biên dịch từ bản sao `build-src` — cần đồng bộ 4 file này sang build-src ở bước build (không thuộc phạm vi asm2).
