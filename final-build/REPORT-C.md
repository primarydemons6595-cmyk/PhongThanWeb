# Báo cáo giai đoạn C — IO (XPackFile shim) + Lua

Ngày: 2026-11-29. Source: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Backup bản gốc: `web-port/final-build/backup-C/` (giữ cấu trúc tương đối từ
PhongThanSource: `Sources/Engine/Src/XPackFile.{cpp,h}`,
`Sources/Library/LuaLib/src/{LuaExtend.c,ldo.c}`).
Log kiểm chứng: `web-port/final-build/logs-C/` (`lua-emcc.log`, `xpackfile-emcc.log`).
Không commit/push. Không đụng PhongThanClient.cpp, NetConnectAgent.cpp,
KCanvas.cpp, Represent2, Rainbow.

---

## 1. File đã sửa / tạo

| File | Thay đổi |
|---|---|
| `Sources/Engine/Src/PtWebIo.h` | **MỚI** — contract + khai báo 2 import JS (xem mục 2). Toàn bộ nội dung trong `#if defined(__EMSCRIPTEN__)`; ngoài guard thì rỗng (khuôn PtWebPresent.h/PtWebSound.h). Đặt cạnh XPackFile vì chỉ XPackFile dùng ở giai đoạn này. |
| `Sources/Engine/Src/XPackFile.h` | Chỉ thêm khối guarded: include `PtWebIo.h`; khai báo 3 method `WebOpen/WebClose/WebRead`; 7 member web (path copy, đệm trang 16 KB, trạng thái trang — 3 member đổi trong hàm const nên `mutable`). |
| `Sources/Engine/Src/XPackFile.cpp` | Chỉ thêm nhánh `#if defined(__EMSCRIPTEN__)` tại đúng các điểm Win32 (xem mục 3) + cài đặt WebOpen/WebClose/WebRead + guard `#if !defined(__EMSCRIPTEN__)` quanh `#include <crtdbg.h>` (header chỉ có trên Win32; `_ASSERT` ở nhánh web đã có sẵn trong KWin32.h:14). Nhánh `#else` giữ nguyên 100% (kiểm chứng mục 5.1). |
| `Sources/Library/LuaLib/src/LuaExtend.c` | Dòng 9: `#include "Lua.h"` → `#include "lua.h"` (không guard — mục 4). |
| `Sources/Library/LuaLib/src/ldo.c` | Dòng 388: lvalue-cast → cú pháp chuẩn tương đương (không guard — mục 4). |
| `lua.c` | **Không sửa** (đúng chỉ đạo): file có `main()` tại `lua.c:347`, giai đoạn E loại khỏi danh sách biên dịch wasm. |

## 2. Contract `ptw_js_read_range` (chốt ở đầu `PtWebIo.h`, version 1)

Chữ ký C (khai báo `extern "C"` trong PtWebIo.h):

```c
int ptw_js_read_range(const char* path, unsigned int offset,
                      void* dst, unsigned int length);
int ptw_js_file_size (const char* path, unsigned int* pSizeOut);
```

- **Ai sở hữu buffer:** `dst` trỏ vào heap wasm, là **đệm trang do C++ sở hữu**
  (member `m_pWebPageCache` của XPackFile, cấp phát `PTW_PAK_PAGE_SIZE` = 16384
  byte lúc WebOpen, giải phóng lúc WebClose). JS chỉ **ghi đồng bộ** vào đó
  (`HEAPU8.set(bytes, dst)`) trong lúc gọi, không giữ offset sau khi trả về
  (heap tăng trưởng làm detach ArrayBuffer). Chuỗi `path` cũng do C++ sở hữu,
  JS phải sao chép nếu muốn giữ.
- **Ngữ nghĩa `ptw_js_read_range`:** sao chép byte `[offset, offset+length)`
  của file tĩnh `path` (đường dẫn UTF-8, `/`, giữ hoa/thường, đúng chuỗi đã
  truyền cho `XPackFile::Open`; JS tự resolve theo gốc dữ liệu web/manifest
  bước 5) vào `dst`. Trả **số byte đã ghi** (0..length); trả ngắn hơn length
  **chỉ** được phép ở cuối file; trả **< 0** khi lỗi (thiếu file, HTTP lỗi,
  Range không được tôn trọng). C++ coi trả 0 hoặc trang ngắn giữa chừng là
  hỏng toàn bộ lần đọc (tương đương ReadFile lỗi). Hàm **bắt buộc đồng bộ**:
  khi trả về, byte phải đã nằm trong heap (cache trang đã nạp sẵn / IndexedDB
  / synchronous XHR Range) — trả promise là vi phạm contract.
- **Phía C++ chỉ gọi theo trang:** offset luôn canh biên 16384, length luôn
  đúng 16384 (JS vẫn phải xử lý đúng mọi length). Mọi lần đọc của game
  (header, bảng index, dữ liệu phần tử) đều chảy qua đệm 1 trang này trong
  `XPackFile::WebRead`.
- **`ptw_js_file_size`** (import phụ, bắt buộc phải có): ghi tổng kích thước
  pak vào `*pSizeOut`, trả 0 khi thành công, < 0 khi lỗi. Lý do: bản gốc dùng
  `GetFileSize` tại XPackFile.cpp:98 (ngoài 3 thao tác được liệt kê trong đề
  bài nhưng có thật trong code) và `Open` kiểm chứng header + mọi mục index
  theo tổng kích thước này — không có nó thì không mở được pak. Đây là tương
  đương GetFileSize, cùng quy tắc đồng bộ/sở hữu như trên.
- **Ghi nhật ký truy cập (cho hotlist bước 5):** mỗi lần `ptw_js_read_range`
  phải ghi 1 dòng `path<TAB>offset<TAB>length`; `ptw_js_file_size` ghi dạng
  chỉ-path. Lỗi phía JS không được throw ngược vào C++, chỉ qua giá trị trả về
  âm.

## 3. Ánh xạ thao tác Win32 → web trong XPackFile.cpp

| Điểm gốc | Nhánh web |
|---|---|
| `CreateFile` (:95) | `WebOpen(path)`: nhớ bản sao path, hỏi kích thước qua `ptw_js_file_size`, cấp đệm trang. `m_hFile` được gán **marker giả** `(HANDLE)1` để vòng lặp kiểm chứng platform-neutral phía dưới chạy nguyên vẹn không sửa một dòng. |
| `GetFileSize` (:98) | `m_uFileSize = m_uWebFileSize` (đã lấy ở WebOpen). |
| `ReadFile` header (:107) | `WebRead(&Header, 0, sizeof(Header))`, `dwReaded = sizeof(Header)`. |
| `SetFilePointer` + `ReadFile` bảng index (:126, :130) | Một `WebRead(m_pIndexList, Header.uIndexTableOffset, dwListSize)`, `dwReaded = dwListSize`. |
| `CloseHandle` (:184-188) | `WebClose()`: free path copy + đệm trang, reset trạng thái; `m_hFile = INVALID_HANDLE_VALUE`. |
| `SetFilePointer`+`ReadFile` trong `DirectRead` (:222, :224) | Sau cùng kiểm tra biên như gốc: `WebRead(pBuffer, uOffset, uSize)` qua đệm trang. |

Hệ quả: toàn bộ logic kiểm chứng header/index và đường đọc
DirectRead/ExtractRead/GetSprHeader/GetSprFrame dùng **chung một bản code**
cho cả hai nền tảng; chỉ 5 điểm chạm IO là rẽ nhánh.

Lưu ý phụ trong PtWebIo.h: nhánh non-Windows của KWin32.h chưa định nghĩa
`INVALID_HANDLE_VALUE` và `INVALID_FILE_SIZE` (XPackFile dùng cả hai ở code
platform-neutral) — PtWebIo.h bổ sung cả hai dạng `#ifndef` fallback đúng giá
trị Win32. Không có hai define này thì TU không biên dịch được ở nhánh web.

## 4. Hai sửa Lua — không guard, và lý do

1. **LuaExtend.c:9** `"Lua.h"` → `"lua.h"`: file thật trên đĩa là `lua.h`;
   Windows/VC6 không phân biệt hoa thường nên sửa này **vô hại trên VC6**
   (vẫn mở đúng file đó) và bắt buộc trên Linux/clang (phân biệt hoa thường).
2. **ldo.c:388**: gốc `if((FILE *)pFile = fopen( "c:\\luaerror.txt", "wa" ))`
   (gán vào lvalue-cast — cú pháp riêng VC6, clang cấm). `pFile` đã được khai
   báo `FILE * pFile = NULL;` ở đầu `luaD_breakrun`, nên viết lại tương đương
   thuần C89:
   ```c
   pFile = fopen( "c:\\luaerror.txt", "wa" );
   if (pFile)
   {
   ```
   Hành vi giữ nguyên 100%: vẫn mở `c:\luaerror.txt` chế độ `"wa"` khi lỗi
   không hồi phục được, vẫn ghi cùng chuỗi debug, vẫn fclose. Cú pháp chuẩn
   này biên dịch đúng trên cả VC6 lẫn clang nên **không cần guard** — đã chứng
   minh bằng emcc (mục 5.2); phía VC6 là cú pháp C89 thông thường, không có
   yếu tố riêng nền tảng nào.

## 5. Kiểm chứng (số liệu thật)

### 5.1 Nhánh Win32 giống hệt gốc
Bộ chọn nhánh tự viết (giải quyết mọi `#if/#else/#endif` nhắc tới
`__EMSCRIPTEN__` theo hướng false, giữ nguyên các điều kiện khác như
`#ifndef _SERVER`), sau đó strip toàn bộ comment và chuẩn hoá khoảng trắng:
**XPackFile.cpp: IDENTICAL; XPackFile.h: IDENTICAL** so với backup-C.

### 5.2 Lua — emcc 7.0.1
Lệnh (như bước 6): `emcc -c <file> -I. -Ibaselib -std=gnu89` trong
`LuaLib/src`, trên **source thật đã sửa**:
- Toàn cây có 26 file `.c`. Trừ `lua.c` và `ltests.c`: **24/24 đạt, 0 lỗi**.
- Biên dịch thêm riêng `ltests.c`: **đạt** — tức bộ 25 file của bước 6
  (26 − lua.c) cũng đạt **25/25** sau khi áp 2 sửa vào source thật.
  (Đề bài ghi "25 file trừ lua.c và ltests.c" — số đúng theo cây hiện tại là
  24; cả hai cách đếm đều đã kiểm chứng đạt hết.)

### 5.3 XPackFile — em++ (emsdk 7.0.1)
Lệnh (include path + cờ lấy từ `build-trial.sh` bước 4):
`em++ -fsyntax-only -std=gnu++98 -fdeclspec -D_STANDALONE -include string.h
-I<Engine/Src,Include,Engine> -I<Headers> -I<MultiServer/Common> -I<Core/Src>
-I<Represent2> -I<Rainbow> XPackFile.cpp`
→ **rc=0, 0 lỗi**. Biên dịch thật `em++ -c` cùng cờ: **rc=0**, ra object
17.194 byte. PtWebIo.h đứng một mình: `em++ -fsyntax-only` đạt; `g++` (không
Emscripten, header rỗng) đạt.

Hai nấc thang lỗi đã gặp trên đường tới 0 lỗi, cần ghi rõ:
1. `crtdbg.h file not found` — do include không guard ở XPackFile.cpp:11;
   **đã xử lý trong phạm vi C** bằng guard (mục 1), lần chạy cuối không cần
   stub nữa.
2. `KWin32.h:322: use of undeclared identifier 'memcmp'` — lỗi **có sẵn**
   trong khối stub Emscripten của KWin32.h (dùng memcmp mà không include
   `<string.h>`; các TU ở bước 4 thoát được nhờ include string.h trước đó).
   KWin32.h **ngoài phạm vi C** nên không sửa; lần kiểm chứng dùng cờ
   `-include string.h` (chỉ là cờ biên dịch, không đổi source). Giai đoạn E/A
   phải xử lý dứt điểm (thêm `#include <string.h>` vào khối stub của
   KWin32.h hoặc giữ cờ `-include string.h` trong build script).

### 5.4 Cân bằng #if/#endif
XPackFile.cpp 12/12, XPackFile.h 4/4, PtWebIo.h 6/6 — cân bằng.

## 6. Kết luận ZPackFile / ZSPRPackFile — KHÔNG sửa

Bằng chứng client không dùng đường này:
- `Engine.dsp` chỉ chứa `XPackFile.cpp/.h`; **không** có ZPackFile.cpp,
  ZSPRPackFile.cpp, KPakMake.cpp, KImageRes.cpp (grep dsp = 0).
- Chỗ include duy nhất của `ZPackFile.h` là `KPakMake.cpp:429` — tool đóng
  pak (nhóm (c) ở báo cáo bước 6), không thuộc client phát hành.
- `KImageRes.cpp:274` có gọi `g_pPakList->getPackFile(index)` /
  `Search(...)` trả `ZSPRPackFile*`, nhưng **hai method đó không tồn tại**
  trong `KPakList` hiện tại (KPakList.h chỉ có API XPackFile) — đoạn code này
  không biên dịch nổi với header hiện tại, tức mã chết/di sản, và file cũng
  không nằm trong dsp.
- Đường pak thật của client: `KPakList` giữ `XPackFile*`
  (KPakList.h:38, KPakList.cpp:196) — đã shim ở mục 3 là đủ.

Nếu sau này cây dữ liệu phát hành xuất hiện pak SPR định dạng cũ cần
ZSPRPackFile thật, áp cùng khuôn PtWebIo (đọc trang qua ptw_js_read_range)
là việc riêng — hiện không có bằng chứng cần làm.

## 7. Điều giai đoạn E cần biết

1. **File mới phải thêm vào TU list:** `Sources/Engine/Src/PtWebIo.h` là
   header-only (không có .cpp đi kèm) — chỉ cần đảm bảo thư mục
   `Sources/Engine/Src` có trong include path (đã có sẵn). Không có TU mới.
2. **Cờ link bắt buộc:** `--js-library` chứa cài đặt thật của
   `ptw_js_read_range` và `ptw_js_file_size` (tên trong JS sinh ra:
   `_ptw_js_read_range`, `_ptw_js_file_size`); thiếu là lỗi undefined symbol
   khi link. Cài đặt JS phải **đồng bộ** theo contract mục 2 và ghi nhật ký
   truy cập đúng định dạng bước 5.
3. **LuaLib:** biên dịch 24 file `.c` (toàn bộ trừ `lua.c`, `ltests.c`) với
   `-I LuaLib/src -I LuaLib/src/baselib`, nhớ `-fdeclspec` như bước 4 đã ghi
   cho LuaLib.h phía Engine. `lua.c` loại vì có `main()`.
4. **KWin32.h / memcmp:** xử lý như mục 5.3.2 trước khi build full client.
5. Chưa có kiểm chứng runtime cho logic phân trang WebRead (mới ở mức biên
   dịch + đọc code): khi giai đoạn B/E có JS thật, nên test mở một pak thật
   qua shim (đọc header + index + một phần tử nén UCL) trước khi chạy full
   client.
