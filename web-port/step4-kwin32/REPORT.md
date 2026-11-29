# Báo cáo step4-kwin32 — Biên dịch THẬT bằng Emscripten lần đầu + mở rộng stub KWin32 theo lỗi thật (bước 4 port Web/Emscripten)

Ngày: 2026-11-28. Source: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Sao lưu gốc trước khi sửa: `web-port/step4-kwin32/backup/` (4 file: KWin32.h, KCriticalSection.h, KDInput.h, KFileDialog.h — giữ cấu trúc đường dẫn).
Không commit, không push. Mọi con số lỗi trong báo cáo này đều đếm từ log đã lưu trong `web-port/step4-kwin32/logs/` (baseline-round0 / round1-branchfix / round2-ddraw-stub / final).
Quy ước như các bước trước: thay đổi C++ bọc `#if defined(__EMSCRIPTEN__)` (hoặc điều kiện có thêm `!defined(__EMSCRIPTEN__)`), nhánh Win32/VC6 giữ nguyên (mục 6).

## 1. Môi trường biên dịch thật

- **emsdk 7.0.1** cài tại `~/workspace/tools/emsdk` (bản ổn định gần nhất theo `emsdk list`: "recommended precompiled SDK 7.0.1").
  - `emcc --version`: **7.0.1** (ac0578743420bcbe9a4f77d0b6599c25f8d43702); clang **24.0.0git**; node đóng kèm 24.19.0.
  - Sự cố cài đặt (ghi thật): lần cài đầu **thất bại** — tar giải nén node báo `Cannot change ownership to uid 1000: Operation not permitted` (VM chạy root nhưng bị giới hạn chown). Khắc phục: `TAR_OPTIONS=--no-same-owner ./emsdk install 7.0.1` → cài + activate thành công. Lệnh này cần ghi lại cho mọi lần cài lại trên VM này.
- Script biên dịch thử: `web-port/step4-kwin32/build-trial.sh` — `em++ -fsyntax-only -std=gnu++98 -fdeclspec -D_STANDALONE -Wno-everything` + include path lấy từ các `.dsp` (Engine.dsp: `Engine/Include`; Represent2.dsp; Rainbow.dsp: `MultiServer/Common`; PhongThanClient.dsp: `Engine/Src`, `Core/Src`, `Headers`...). `-D_STANDALONE` tắt `__declspec(dllexport/import)` của `ENGINE_API` (KWin32.h:11-19) cho mục đích thử syntax, không sửa code. `-fdeclspec` xử lý `__declspec` trong `Engine/Include/LuaLib.h` (nếu không có cờ này: 12 lỗi tại LuaLib.h:96-122 — đã gặp thật ở vòng trung gian).
- Lưu ý nền tảng quan trọng, là gốc của vòng lỗi đầu tiên: **emcc KHÔNG định nghĩa `__linux`** — nên điều kiện rẽ nhánh cũ `#ifndef __linux` của KWin32.h đẩy bản web vào nhánh Windows (`winsock2.h`/`windows.h`).

## 2. Danh sách TU đã thử (15)

Phase 1 (Engine cốt lõi, các file đã shim ở bước 1): KDrawBase, KColors, KMemBase, KStrBase, KCanvas, KDrawSprite, KDrawSpriteAlpha, KDrawBitmap, KDrawBitmap16, KDrawFont, KDrawDotFont, KDrawFade (.cpp trong `Sources/Engine/Src/`).
Phase 2 (mở rộng): `Represent/Represent2/KRepresentShell2.cpp`, `MultiServer/Rainbow/PtWebRelayClient.cpp`, `GameClient/PhongThanClient.cpp`.

## 3. Burn-down lỗi theo vòng (đếm `error:` trong log; `*` = chạm trần `-ferror-limit=20` mặc định của clang)

| TU | Vòng 0 (gốc) | Vòng 1 (sửa rẽ nhánh) | Vòng 2 (+stub DDraw/GDI/SEH) | Cuối |
|---|---|---|---|---|
| KDrawBase.cpp | 1 (fatal) | 19 | 0 | **0 ✓** |
| KColors.cpp | 1 (fatal) | 17 | 0 | **0 ✓** |
| KMemBase.cpp | 1 (fatal) | 0 | 0 | **0 ✓** |
| KStrBase.cpp | 1 (fatal) | 0 | 0 | **0 ✓** |
| KCanvas.cpp | 1 (fatal) | 20* | 2 | **0 ✓** |
| KDrawSprite.cpp | 1 (fatal) | 2 | 0 | **0 ✓** |
| KDrawSpriteAlpha.cpp | 1 (fatal) | 2 | 0 | **0 ✓** |
| KDrawBitmap.cpp | 1 (fatal) | 2 | 0 | **0 ✓** |
| KDrawBitmap16.cpp | 1 (fatal) | 2 | 0 | **0 ✓** |
| KDrawFont.cpp | 1 (fatal) | 2 | 0 | **0 ✓** |
| KDrawDotFont.cpp | 1 (fatal) | 4 | 2 | 2 (nhóm f) |
| KDrawFade.cpp | 1 (fatal) | 19 | 0 | **0 ✓** |
| **Phase 1 tổng** | **12** | **89** | **4** | **2 — sạch 11/12 TU** |
| KRepresentShell2.cpp | — | 1 (fatal) | 1 (fatal) | 1 (nhóm b, ngoài phạm vi Engine) |
| PtWebRelayClient.cpp | — | 1 (fatal) | 1 (fatal) | 1 (nhóm b, ngoài phạm vi Engine) |
| PhongThanClient.cpp | — | 16 | 8 → 10 → 20* | 20* (3 nguyên nhân gốc, nhóm c) |

Số lỗi vòng 1 cao hơn vòng 0 là thật và dễ hiểu: vòng 0 mỗi TU chết ngay ở lỗi fatal đầu tiên (`winsock2.h` không tồn tại); sửa rẽ nhánh xong clang mới đi sâu và phơi toàn bộ lỗi thật phía sau.

## 4. Phân loại lỗi thật theo nhóm

- **(a) Thiếu typedef/hàm Win32 trong nhánh stub** — nhóm lớn nhất: kiểu DirectDraw (`LPDIRECTDRAW`, `LPDIRECTDRAWSURFACE`, `DDSURFACEDESC`, `DDPIXELFORMAT`, `DDSCAPS`, hằng `DD_OK`/`DDLOCK_WAIT`/`DDBLT_WAIT`/`DDERR_SURFACELOST`...) dùng trong KDDraw.h/KCanvas.h; GDI (`BITMAPINFO`, `BITMAPINFOHEADER`, `BI_RGB`, `SRCCOPY`, `SaveDC`/`RestoreDC`/`StretchDIBits`/`GetDC`/`GetClientRect`/`IsIconic`/`IsBadReadPtr`/`GetLastError`, `DDBLTFX`/`DDBLT_COLORFILL`) dùng trong PhongThanWindowPresent.h/KCanvas.cpp; `SIZE`, `PINT`, `OPENFILENAME`, `LPDIRECTSOUND(B
...[truncated 7242 chars]