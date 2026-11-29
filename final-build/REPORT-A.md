# Báo cáo GIAI ĐOẠN A — Factory tĩnh Represent2 + mạng, KCanvas surface bộ nhớ, guard ngoài Engine

Ngày: 2026-11-29. Source: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Backup gốc trước khi sửa: `web-port/final-build/backup-A/` (12 file, giữ cấu trúc đường dẫn tương đối từ PhongThanSource).
Không commit, không push. Không đụng XPackFile.cpp, LuaLib, không viết JS/html.
Mọi thay đổi đều bọc `#if defined(__EMSCRIPTEN__)` / `#elif` / `#if !defined(__EMSCRIPTEN__)`; nhánh Win32/VC6 giữ nguyên (chứng minh ở mục Kiểm chứng).

Lưu ý về nguồn sự thật: `step4-kwin32/REPORT.md` trên đĩa bị cắt cụt giữa mục 4 (file chỉ 4.947 byte, kết thúc giữa câu "(LPDIRECTSOUND(B"). Phần phân loại lỗi còn lại được lấy từ `step4-kwin32/logs/final/` và từ chính source — đủ để thực thi giai đoạn A, nhưng cha nên biết file báo cáo step4 không đầy đủ.

## 1. File đã sửa / tạo

### A1. Factory tĩnh Represent2
| File | Thay đổi |
|---|---|
| `Sources/Represent/Represent2/PtWebRepresentFactory.h` | **File mới.** Khai báo `iRepresentShell* PtWeb_CreateRepresentShell();` (toàn bộ nội dung trong `#if defined(__EMSCRIPTEN__)`), kèm ghi chú hợp đồng sở hữu giống `CreateRepresentShell`. |
| `Sources/Represent/Represent2/KRepresentShell2.cpp` | Thêm cài đặt `PtWeb_CreateRepresentShell()` ngay dưới `CreateRepresentShell()` sẵn có: `return (new KRepresentShell2);` — bọc `#if defined(__EMSCRIPTEN__)`. (Kiểm tra trước khi sửa: tên này chưa tồn tại trong code.) |
| `Sources/GameClient/PhongThanClient.cpp` | (a) Thêm `#include "../../Represent/Represent2/PtWebRepresentFactory.h"` trong nhánh web. (b) `InitRepresentShell`: cấu trúc `#ifdef DYNAMIC_LINK_REPRESENT_LIBRARY / #else / #endif` đổi thành `#if defined(__EMSCRIPTEN__) → PtWeb_CreateRepresentShell() (NULL thì ERR_T_MODULE_INIT_FAILED) / #elif defined(DYNAMIC_LINK_REPRESENT_LIBRARY) → đường LoadLibrary gốc / #else → đường tĩnh gốc / #endif`. Nhánh web không còn LoadLibrary/GetProcAddress("Represent2.dll"). |

### A2. Factory tĩnh mạng
| File | Thay đổi |
|---|---|
| `Sources/MultiServer/Rainbow/PtWebRelayClient.h` | Thêm khai báo `IClientFactory* PtWeb_CreateClientFactory();` (trong guard `__EMSCRIPTEN__` sẵn có của file). |
| `Sources/MultiServer/Rainbow/PtWebRelayClient.cpp` | Thêm lớp `CPtWebClientFactory : public IClientFactory` + hàm `PtWeb_CreateClientFactory()` ở cuối file (trong guard `__EMSCRIPTEN__`). Khuôn chép đúng `CPtClientFactory` của `PtEmbeddedTransport.cpp`: QueryInterface (IID_IUnknown/IID_IClientFactory), AddRef/Release đếm ref, `SetEnvironment(bufferSize)` ghi lại dung lượng gói (mặc định 8192), `CreateClientInterface` chỉ nhận IID_IESClient/IID_IUnknown, tạo `CPtWebRelayClient(m_bufferSize)` và `AddRef()` một lần trước khi trả (vì ctor của CPtWebRelayClient khởi tạo refcount = 0, khác CPtVirtualClient bắt đầu ở 1 — tổng sở hữu phía caller vẫn là 1 ref như bản embedded). |
| `Sources/GameClient/NetConnect/NetConnectAgent.cpp` | (a) `#include <objbase.h>` + `<initguid.h>` bọc `#if !defined(__EMSCRIPTEN__)`. (b) `#include "../Embedded/PtEmbedded.h"` đổi thành rẽ nhánh: web include `../../MultiServer/Rainbow/PtWebRelayClient.h`, còn lại giữ PtEmbedded.h. (c) `Initialize()`: nhánh `#if defined(__EMSCRIPTEN__)` đứng đầu — `m_pClientFactory = PtWeb_CreateClientFactory(); SetEnvironment(1024 * 512); return true;` — toàn bộ thân gốc (embedded + LoadLibrary Rainbow.dll) nằm nguyên trong `#else`. (d) `Exit()`: `PtEmbedded_Shutdown()` bọc `#if !defined(__EMSCRIPTEN__)`. (e) `Breathe()`: `PtEmbedded_Pump()` bọc tương tự (web không có host nhúng; callback WebSocket chạy trên main thread). |

### A3. KCanvas surface bộ nhớ + PrepareSurface
| File | Thay đổi |
|---|---|
| `Sources/Engine/Src/KCanvas.h` | Thêm member `void* m_pWebBuffer;` trong `#if defined(__EMSCRIPTEN__)` ở phần private. |
| `Sources/Engine/Src/KCanvas.cpp` | Nhánh web (`#if defined(__EMSCRIPTEN__)`) cho: ctor (khởi tạo NULL); `Init` — không chạm `g_pDirectDraw`, đặt `m_nMask16 = RGB_565`, `m_nMask32 = 0`, screen width/height = nWidth/nHeight, `m_nScreenPitch = nWidth*2`, `m_dwScreenMode = WINDOWMODE`, cấp `malloc(w*h*2)`, trả về buffer != NULL; `Terminate` — `free` buffer; `LockCanvas` — trả `m_pWebBuffer` + `nPitch = m_nWidth*2`; `UnlockCanvas` — no-op; `FillCanvas` — điền WORD toàn buffer; `Clear` — điền WORD toàn buffer (khớp ngữ nghĩa gốc: Blt NULL rect = toàn surface, bỏ qua tham số vùng); `BltSurface` — no-op; `UpdateScreen` — không gọi `UpdateBackBuffer` (present do `KRepresentShell2::RepresentEnd` làm qua PtWebPresent như step2 đã chốt). |
| `Sources/Engine/Src/PhongThanCanvasRecovery.inl` | `KCanvas::PrepareSurface()`: nhánh web trả `m_pWebBuffer ? 1 : 0`. **Bắt buộc phải có**: `KRepresentShell2::RepresentBegin` gọi PrepareSurface và hủy frame nếu nó trả 0; surface RAM không bao giờ "lost" nên trả 1 (ready) là đúng ngữ nghĩa. |
| KDirectDraw shim | **Không cần thêm trong phạm vi A**: đường Init/present của web không còn deref `g_pDirectDraw` (Init rẽ nhánh trước khi chạm, present đi qua LockCanvas). Các hàm present cũ (UpdateBackBuffer/UpdateFrontBuffer) vẫn biên dịch nhờ stub DirectDraw của step4 và không được gọi trên web. `g_pDirectDraw` chỉ còn là extern khai báo trong KDDraw.h; TU `KDDraw.cpp` (định nghĩa nó + KDirectDraw) là việc của giai đoạn E khi chốt danh sách TU/link. |

### A4. Guard ngoài Engine + Win32 lẻ trong GameInit
| File | Thay đổi |
|---|---|
| `Sources/Represent/Represent2/KImageStore2.h` | `#include <ddraw.h>` (dòng 13) bọc `#if !defined(__EMSCRIPTEN__)`. |
| `Sources/MultiServer/Rainbow/Interface/RainbowInterface.h` | Khối `#ifndef _WINDOWS_ → #include <windows.h>` đổi thành: `#if defined(__EMSCRIPTEN__) → #include "KWin32.h"` / `#elif !defined(_WINDOWS_) → windows.h như gốc` / `#endif`. |
| `Sources/MultiServer/Rainbow/Interface/IClient.h` | **Mở rộng nhỏ của A4 (cùng khuôn, cùng chuỗi include — xin ghi rõ):** `#include <objbase.h>` bọc `#if !defined(__EMSCRIPTEN__)`; trên web COM shim đến qua RainbowInterface.h → KWin32.h. Bản sao `Headers/IClient.h` **không** đụng (không nằm trong chuỗi TU của giai đoạn A sau khi NetConnectAgent rẽ nhánh khỏi PtEmbedded.h). |
| `Sources/Engine/Src/KWin32.h` | Mở rộng stub `__EMSCRIPTEN__` (đây là "stub tối thiểu đã có trong KWin32.h" mà A4 nhắc): thêm COM shim — `VOID`, `ULONG`, `IID`/`REFIID`, `IUnknown` (3 hàm thuần ảo), `DECLARE_INTERFACE_`/`DECLARE_INTERFACE`, `STDMETHOD`/`STDMETHOD_`/`STDMETHODIMP`/`STDMETHODIMP_`, `PURE`, `STDAPI`, `E_POINTER`/`E_NOINTERFACE`/`E_OUTOFMEMORY`, `DEFINE_GUID` (bản static theo TU, so sánh GUID bằng memcmp qua `operator==`/`!=`), `DEFINE_GUID(IID_IUnknown, 00000000-0000-0000-C000-000000000046);`, `#include <string.h>`. |
| `Sources/GameClient/PhongThanClient.cpp` (GameInit) | (a) Khối `GetModuleFileNameA`/`SetCurrentDirectoryA` bọc `#if !defined(__EMSCRIPTEN__)` (web: MEMFS root là gốc dữ liệu). (b) `SetWindowText(g_GetMainHWnd(), g_szGameName)` bọc tương tự. (c) `timeBeginPeriod(1)`: nhánh web đặt `m_TimerPeriodActive = false`, nhánh còn lại giữ nguyên. `timeEndPeriod(1)` trong GameExit không cần guard riêng: nó chỉ chạy khi `m_TimerPeriodActive` đúng, mà web luôn đặt false. (d) LoadLibrary trong GameInit: không có lời gọi LoadLibrary trực tiếp nào khác ngoài InitRepresentShell (đã xử lý ở A1) và khối `FreeLibrary(l_hRepresentModule)` ở GameExit — trên web module luôn NULL nên khối đó không thực thi. |

## 2. Kiểm chứng (số liệu thật)

Công cụ: emsdk 7.0.1 (`source ~/workspace/tools/emsdk/emsdk_env.sh`), cờ như `step4-kwin32/build-trial.sh`: `em++ -fsyntax-only -std=gnu++98 -fdeclspec -D_STANDALONE -Wno-everything` + include path của build-trial cộng thêm `-I Sources/GameClient -I Sources/Represent/iRepresent`. Log đầy đủ: `web-port/final-build/logs/{before-A,after-A,after-A2,final-A}/`.

### 2a. Mô phỏng chọn nhánh Win32 (strip comment, chọn nhánh `__EMSCRIPTEN__` không định nghĩa, so với backup-A)
**12/12 file GIỐNG HỆT bản gốc**: PhongThanClient.cpp, NetConnectAgent.cpp, KCanvas.cpp, KCanvas.h, KWin32.h, PhongThanCanvasRecovery.inl, KRepresentShell2.cpp, KImageStore2.h, RainbowInterface.h, IClient.h, PtWebRelayClient.h, PtWebRelayClient.cpp → build VC6/Windows không đổi hành vi.

### 2b. Cân bằng tiền xử lý
13/13 file (12 sửa + 1 mới) cân bằng `#if/#ifdef/#ifndef` = `#endif`, độ sâu cuối = 0.

### 2c. em++ -fsyntax-only, số lỗi trước → sau
| TU | Trước A | Sau A (final-A) | Ghi chú |
|---|---|---|---|
| `Sources/Engine/Src/KCanvas.cpp` | 0 | **0** ✓ | RAM canvas biên dịch sạch |
| `Sources/GameClient/PhongThanClient.cpp` | 20 (chạm trần) | 20 (chạm trần) | **Tập lỗi giống hệt baseline** (đã diff xác nhận) — toàn bộ là nhóm (c) cũ của step4, không lỗi nào do giai đoạn A |
| `Sources/GameClient/NetConnect/NetConnectAgent.cpp` | 1 (fatal objbase.h) | 6 | Đi sâu hơn: 5 lỗi for-scope `PhongThanPet.h:36` (nhóm c cũ) + 1 fatal ở NetConnectAgent.h (xem mục 3) |
| `Sources/Represent/Represent2/KRepresentShell2.cpp` | 1 (fatal ddraw.h) | 1 | ddraw.h đã hết; lỗi còn lại là include sai case có sẵn (mục 3) |
| `Sources/MultiServer/Rainbow/PtWebRelayClient.cpp` | 1 (fatal windows.h) | 1 | windows.h đã hết; lỗi còn lại là crtdbg.h ở header Common (mục 3) |

### 2d. Kiểm chứng bổ sung (cô lập lỗi ngoài phạm vi)
- Với stub `crtdbg.h` rỗng đặt ở /tmp (không đụng source), `PtWebRelayClient.cpp` — gồm cả factory mới — chỉ còn **2 lỗi**, cả hai là API WebSocket của emsdk 7.0.1 đã đổi so với step3 (mục 3).
- TU test riêng gồm `KRepresentShell2.h` + `PtWebRepresentFactory.h` + lời gọi `PtWeb_CreateRepresentShell()`: **biên dịch sạch** — chuỗi header Represent2 (gồm guard ddraw.h mới) và khai báo factory hợp lệ.

## 3. Lỗi còn lại (ngoài phạm vi A — không tự mở rộng)
1. **Nhóm (c) step4, VC6-ism** (chặn PhongThanClient.cpp ở trần 20 và NetConnectAgent.cpp): `UiESCDlg.h:22` CloseWindow override; `Headers/PhongThanPet.h:36` biến vòng for rò scope; `Headers/PhongThanCharacter.h:159+` hậu tố `ui64`/for-scope. Cần xử lý ở giai đoạn sửa VC6-ism riêng (step4 đã phân loại).
2. **`Sources/GameClient/NetConnect/NetConnectAgent.h:13`**: `#include "../../../Headers/iClient.h"` — file thật là `IClient.h` (hoa/thường). Windows bỏ qua, filesystem case-sensitive (Linux/emscripten) báo fatal. Sửa 1 ký tự, nhưng file không nằm trong danh sách A — để giai đoạn E/quyết định riêng.
3. **`Sources/Represent/Represent2/KRepresentShell2.cpp:25`**: `#include "../../Engine/src/KColors.h"` — thư mục thật là `Src`. Cùng loại lỗi case như trên, có sẵn từ trước, bị fatal ddraw.h che khuất cho tới nay.
4. **`Sources/MultiServer/Common/KSG_EncodeDecode.h:14`**: `#include <crtdbg.h>` không tồn tại trên emscripten — chặn PtWebRelayClient.cpp ở lần biên dịch chuẩn. Thuộc vùng Common/step1, ngoài phạm vi A.
5. **API WebSocket emsdk 7.0.1 vs step3** (đúng rủi ro step3 REPORT §6 đã dự báo): `emscripten_websocket_new(url, NULL)` không còn — bản 7.0.1 dùng struct `EmscriptenWebSocketCreateAttributes`; `EmscriptenWebSocketMessageEvent.isBinary` không còn. Nằm trong thân CPtWebRelayClient của step3 (dòng 148, 327), không thuộc A; giai đoạn chốt build (E) phải đối chiếu lại khi chọn phiên bản emsdk/cài đặt transport.

## 4. Danh sách cho GIAI ĐOẠN E (build script) — ký hiệu/hàm mới & TU

Hàm factory mới (đều chỉ tồn tại khi biên dịch có `__EMSCRIPTEN__`):
- `iRepresentShell* PtWeb_CreateRepresentShell()` — khai báo: `Sources/Represent/Represent2/PtWebRepresentFactory.h`; cài đặt: **trong `KRepresentShell2.cpp` sẵn có** (không có .cpp mới cho A1).
- `IClientFactory* PtWeb_CreateClientFactory()` — khai báo: `Sources/MultiServer/Rainbow/PtWebRelayClient.h`; cài đặt: **trong `PtWebRelayClient.cpp` sẵn có** (không có .cpp mới cho A2), kèm lớp nội bộ `CPtWebClientFactory` (chỉ dùng trong TU đó).

File mới duy nhất của giai đoạn A: `Sources/Represent/Represent2/PtWebRepresentFactory.h` (header, không cần thêm TU).

TU liên quan giai đoạn A mà build script phải có trong danh sách liên kết tĩnh (thay cho Represent2.dll / Rainbow.dll):
- `Sources/Represent/Represent2/KRepresentShell2.cpp` (chứa cả CreateRepresentShell lẫn PtWeb_CreateRepresentShell)
- `Sources/MultiServer/Rainbow/PtWebRelayClient.cpp` (chứa CPtWebRelayClient + PtWeb_CreateClientFactory)
- `Sources/Engine/Src/KCanvas.cpp` (đã có từ step4 phase 1)
- `Sources/GameClient/PhongThanClient.cpp`, `Sources/GameClient/NetConnect/NetConnectAgent.cpp`

Macro/cờ: không thêm macro mới; mọi rẽ nhánh dùng `__EMSCRIPTEN__` do emcc tự định nghĩa. Cờ biên dịch giữ như build-trial step4 (`-std=gnu++98 -fdeclspec -D_STANDALONE`). Cờ link: không phát sinh từ giai đoạn A ngoài những gì step2/step3 đã ghi (JS import `ptw_js_present`, `ptw_js_relay_url`; `-lwebsocket.js` cho API WebSocket — nhưng xem lỗi còn lại số 5: chữ ký API ở emsdk 7.0.1 đã khác bản step3 viết, E phải xử lý trước khi link thành công).

Điểm runtime E cần biết: `KCanvas::PrepareSurface()` trên web trả 1 khi buffer RAM tồn tại (PhongThanCanvasRecovery.inl) — RepresentBegin phụ thuộc vào đó; `KCanvas::m_nMask16` trên web luôn là RGB_565 nên PtWebPresent luôn nhận format 565.
