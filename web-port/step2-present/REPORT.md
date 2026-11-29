# Báo cáo step2-present — Entry + vòng lặp chính + present DirectDraw → Web (bước 2 port Web/Emscripten)

Ngày: 2026-11-28. Source: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Sao lưu gốc: `~/workspace/phong-than-offline/web-port/step2-present/backup/` (3 file, giữ cấu trúc đường dẫn; `KRepresentShell2.h` cuối cùng **không cần sửa** — bản sao trùng bản hiện tại).
Không commit, không push. Không đụng mạng/Rainbow (bước 3), không đụng KWin32 stub (bước 4).
Quy ước như bước 1: mọi thay đổi nằm trong `#if defined(__EMSCRIPTEN__)` / `#else` giữ nguyên gốc; nhánh Win32 đã chứng minh giống hệt gốc (mục Kiểm chứng).

## File đã đổi

| File | Thay đổi |
|---|---|
| `Sources/GameClient/PhongThanClient.cpp` | Bọc `WinMain` trong `#if !defined(__EMSCRIPTEN__)`; thêm khối web: `main()` + tick vòng lặp (dòng 165–221, `main` tại :200) |
| `Sources/Represent/Represent2/KRepresentShell2.cpp` | Định nghĩa `PtWebPresent` (:17–21); nhánh web cho `Create` (:198), `Reset` (:1190), destructor (bỏ `m_DirectDraw.Exit()`, :174), và điểm present `RepresentEnd` (:1289, gọi hook :1304) |
| `Sources/Represent/Represent2/PtWebPresent.h` | **File mới duy nhất** — khai báo hook + contract JS đầy đủ (xem mục 3) |

## 1. Điểm present thật nằm ở đâu

Đọc code thật, không theo số dòng khảo sát — chuỗi present của một frame là:

1. **`KRepresentShell2::RepresentEnd()`** — `Sources/Represent/Represent2/KRepresentShell2.cpp:1289`. Đây là điểm present của tầng Represent2: mọi frame vẽ xong đều kết thúc ở đây (`m_Canvas.Changed(true)` rồi present). **Hook web đặt tại đây.**
2. Win32: `m_Canvas.UpdateScreen()` → `KCanvas::UpdateScreen()` (`Sources/Engine/Src/KCanvas.cpp:773`) → `UpdateBackBuffer(NULL)` (`KCanvas.cpp:502`):
   - Cửa sổ: `KDirectDraw::PresentWindowCanvas(m_pSurface, window)`, dự phòng: lock surface + `PhongThanPresentDib` (GDI) lên DC cửa sổ.
   - Toàn màn hình: `g_pDirectDraw->BltToBackBuffer(...)` + `g_pDirectDraw->UpdateScreen(&DestRc)` (flip).

Điều khác với giả định ở khảo sát v1 (mục 2): **canvas không còn là buffer RAM thuần**. Trong source hiện tại, `KCanvas` vẽ trực tiếp vào một DirectDraw surface ngoài màn hình (`m_pSurface = g_pDirectDraw->CreateSurface(w, h)`, `KCanvas.cpp:137`), và cách đọc pixel của nó là `KCanvas::LockCanvas(int& nPitch)` → lock surface, trả `desc.lpSurface` + `desc.lPitch` (`KCanvas.cpp:1322`). Tin tốt: chính file `KRepresentShell2.cpp` đã dùng đúng accessor này để chụp màn hình (`SaveScreenToFile`, :1330 bản gốc) — nhánh web dùng lại nguyên accessor đó, không phát minh đường truy cập mới.

Nhánh web của `RepresentEnd()`:

```cpp
m_Canvas.Changed(true);
#if defined(__EMSCRIPTEN__)
	int nPitch = 0;
	void* pBuffer = m_Canvas.LockCanvas(nPitch);
	if (pBuffer)
	{
		PtWebPresent(pBuffer, m_Canvas.GetWidth(), m_Canvas.GetHeight(),
		             nPitch, (m_Canvas.m_nMask16 == RGB_565) ? 565 : 555);
		m_Canvas.UnlockCanvas();
	}
#else
	m_Canvas.UpdateScreen();
#endif
```

Format lấy từ `m_Canvas.m_nMask16` — mask chính canvas đã ghi lúc `KCanvas::Init` (`RGB_565 = 0xffff`, `RGB_555 = 0x7fff`, `Engine/Src/KDDraw.h:14–15`) — nên nhánh web không cần gọi `m_DirectDraw.GetRGBBitMask16()` như các chỗ cũ trong file.

Các hàm vòng đời thiết bị trong cùng file cũng được bọc nhánh web vì chúng là một phần của đường present: `Create()` (bỏ `m_DirectDraw.Mode/Init` + `InitGdiplus`, giữ `m_Canvas.Init` + `m_ImageStore.Init`, `RIO_Set16BitImageFormat` lấy từ `m_Canvas.m_nMask16`), `Reset()` (chỉ thay canvas; JS tự nhận size mới ở lần present kế), destructor (bỏ `m_DirectDraw.Exit()`).

## 2. Entry + thiết kế vòng lặp chính

### WinMain gốc làm gì (đọc từ code, `PhongThanClient.cpp:89–163` + `Engine/Src/KWin32App.cpp:79–193`)

| Đoạn | Thuần game hay Win32 | Web |
|---|---|---|
| Parse `lpCmdLine`: `-c` → `AllocConsole()`, cuối hàm `FreeConsole()` | Win32 (console tracer) | Bỏ hẳn; `argv` của `main()` hiện không parse (không có nhu cầu tương đương) |
| `hInst = hInstance` | Win32 | `hInst = NULL` — để NULL trung thực, không giả lập handle |
| `MyApp.Init(hInstance)` = `KWin32App::Init` = `InitClass()` + `InitWindow()` + `GameInit()` | `InitClass` (RegisterClass/LoadIcon/LoadCursor) và `InitWindow` (CreateWindowEx, `g_SetMainHWnd`, UpdateWindow, SetFocus) là **Win32 thuần**; `GameInit()` là **game thuần** (config.ini, PakList, RepresentShell, UiInit, CoreShell, NetConnectAgent, timer) | Bỏ `Init`, gọi thẳng `MyApp.GameInit()` |
| `MyApp.Run()` = `KWin32App::Run`: vòng `PeekMessage`; rảnh và `m_bActive \|\| m_bMultiGame` thì `GenerateMsgHoverMsg()` + `GameLoop()`; `GameLoop()` trả FALSE thì PostMessage WM_CLOSE, gặp WM_QUIT thì thoát vòng, cuối cùng `GameExit()` | Message pump là Win32; `GameLoop`/`GameExit` là game | Thay bằng `emscripten_set_main_loop` (dưới đây); `GenerateMsgHoverMsg` (tổng hợp WM_MOUSEHOVER) **không** tái hiện — ghi ở mục Rủi ro |
| `Error_Box()` sau `Run()` | Báo lỗi | Giữ ở đường lỗi: `GameInit()` thất bại → `Error_Box()` + `return 1` |

### Vòng lặp web

```cpp
static void PtWebMainLoopTick()
{
	if (!MyApp.GameLoop())
	{
		emscripten_cancel_main_loop();
		MyApp.GameExit();
	}
}
// trong main(), sau GameInit() thành công:
emscripten_set_main_loop(PtWebMainLoopTick, 0, 1);
```

- `fps = 0` = requestAnimationFrame (~60 lần/giây, đồng bộ vsync, trình duyệt tự dừng khi ẩn tab). **Cố ý không đặt 18**: `KMyApp::GameLoop()` (`PhongThanClient.cpp:434`) tự canh nhịp bằng timer của nó — tick logic đúng `GAME_FPS = 18` nhờ điều kiện `m_GameCounter * 1000 <= elapsed * GAME_FPS`, paint ở `m_RenderFps` 30/54 theo `config.ini [Client] FPS` — và quan trọng nhất, nó gọi `g_NetConnectAgent.Breathe()` ở **mỗi lần gọi**, không phải mỗi tick logic. Đặt vòng lặp ở 18 Hz sẽ bóp nghẹt Breathe và paint 30/54 fps. rAF ~60/s tái hiện đúng hợp đồng của vòng busy-loop gốc ("gọi càng thường xuyên càng tốt", bên trong tự ngủ `Sleep(1)` khi chưa đến việc) mà không đốt CPU.
- Hệ quả phụ đúng ý đồ gốc: nếu một tick logic bị trễ, điều kiện theo `elapsed` tuyệt đối khiến các lần gọi sau đuổi kịp tick (mỗi lần gọi xử lý tối đa 1 tick — giống hệt bản gốc).
- `simulate_infinite_loop = 1`: `main()` trả về ngay, trình duyệt tiếp tục lái tick — mô hình chuẩn của Emscripten cho game loop.
- Thoát: `GameLoop()` trả FALSE (đường thoát game qua UI) → huỷ vòng lặp rồi `GameExit()` một lần — tương đương `Run()` chạy `GameExit()` sau khi vòng message kết thúc.

## 3. Contract JS present (đầy đủ — bản gốc nằm trong `PtWebPresent.h`)

- **Chữ ký C++:** `void PtWebPresent(const void* buffer, int width, int height, int pitchBytes, int format565or555)` → chuyển tiếp nguyên vẹn tới hàm import `extern "C" void ptw_js_present(const void* buffer, int width, int height, int pitchBytes, int format)`.
- **Phía JS phải cung cấp** `ptw_js_present` qua `--js-library` (`mergeInto(LibraryManager.library, {...})`, trong JS sinh ra nó là `_ptw_js_present`) — cùng quy ước đặt tên với các import `ptw_js_*` của bản tham chiếu FS Seaweed. Bước này **không** viết JS/WebGL; hàm import cố ý để undefined.
- **Tham số phía JS (toàn số):** `buffer` = offset byte của pixel đầu tiên trong heap tuyến tính wasm (`Module.HEAPU8.buffer`); `width`, `height` = kích thước canvas (pixel, > 0); `pitchBytes` = số byte mỗi dòng, `>= width * 2`, **có thể có padding — JS phải stride theo pitchBytes**; `format` = `565` hoặc `555`, pixel là WORD little-endian (565: RRRRRGGG GGGBBBBB; 555: 0RRRRRGG GGGBBBBB).
- **Sở hữu / thời gian sống:** buffer thuộc C++ (backing store của canvas surface). Chỉ đảm bảo hợp lệ **trong lúc gọi**: JS phải upload đồng bộ ngay trong hàm (tạo lại texture RGB565 khi size đổi; `gl.texImage2D`/`texSubImage2D` với `UNSIGNED_SHORT_5_6_5` cho 565, `UNSIGNED_SHORT_5_5_5_1` cho 555 — bit thấp của 555 luôn 0 nên alpha nở thành mờ đục hoàn toàn; vẽ 1 quad toàn màn hình lên canvas trang). Không giữ view sang frame sau: canvas được unlock và vẽ lại ngay sau lời gọi, và heap wasm khi grow sẽ detach ArrayBuffer cũ.
- **Nhịp gọi:** theo nhịp paint của game (30 fps, hoặc 54 khi `FPS=1`) do `GameLoop` quyết định — không phải mỗi tick vòng lặp chính, không phải 18 Hz.
- **Lỗi phía JS** (mất WebGL context, không có WebGL) không được throw ngược vào C++; game tiếp tục chạy không hình.

## 4. Kiểm chứng đã chạy (`web-port/step2-present/tests/`)

1. **Cân bằng tiền xử lý:** đếm `#if/#ifdef/#ifndef` vs `#endif` cho 2 file đã sửa — cân bằng, độ sâu cuối = 0.
2. **Mô phỏng chọn nhánh WIN32** (`branch_sim.py`, cùng phương pháp bước 1): phần code được chọn ở cả 2 file **giống hệt bản gốc** (sau strip comment) → build VC6/Windows không đổi hành vi.
3. **Mô phỏng chọn nhánh Emscripten** (`check_web_selection.py`): **17/17 đạt** — `WinMain`/`AllocConsole`/`MyApp.Init`/`MyApp.Run` biến mất, `main()` + `emscripten_set_main_loop(PtWebMainLoopTick, 0, 1)` + `GameInit()` trực tiếp xuất hiện; trong `RepresentEnd`/`Create`/`Reset`/destructor không còn lời gọi DirectDraw/Gdiplus nào, thay bằng `LockCanvas → PtWebPresent → UnlockCanvas`. (Lưu ý kỹ thuật: `KRepresentShell2.cpp` chứa banner `/****to be modify****` khiến regex xoá block-comment ngây thơ nuốt ~1000 dòng — script kiểm tra vì vậy dùng token lời gọi thay vì strip block comment; đã ghi trong script.)
4. **Test syntax + hành vi** (`test_step2.cpp`, trích **nguyên văn** khối `main`/tick từ `PhongThanClient.cpp` và thân `PtWebPresent` từ `KRepresentShell2.cpp`, biên dịch `g++ -std=c++11 -D__EMSCRIPTEN__` với stub `emscripten.h` tối thiểu tự viết): **ALL TESTS PASSED** — gồm: hook chuyển tiếp đủ 5 tham số cho cả 565 và 555; `main` thành công thì đăng ký vòng lặp với `fps=0, simulate=1` và `hInst` giữ NULL; lái tick thủ công: `GameLoop` trả FALSE ở lần 5 → `emscripten_cancel_main_loop` + `GameExit` đúng 1 lần; `GameInit` thất bại → `Error_Box` + mã trả 1, không đăng ký vòng lặp.
5. **`PtWebPresent.h` biên dịch độc lập** ở cả 2 chế độ (`-D__EMSCRIPTEN__` và không) — chế độ web kiểm tra được cả tính tương thích chữ ký của `ptw_js_present`/`PtWebPresent` qua function pointer.
6. `git status`: đúng 2 file sửa + 1 file mới trong phạm vi cho phép (các file `M` còn lại là của bước 1 asm). `KRepresentShell2.h` không đổi. Không commit/push.

## 5. Rủi ro còn lại

- **Phụ thuộc chưa giải quyết (ngoài phạm vi bước 2, ghi rõ để không hiểu lầm là đã chạy được):** nhánh web của `Create`/`RepresentEnd` dựa vào `KCanvas::Init`/`LockCanvas` hoạt động — mà `KCanvas` hiện lấy surface từ `g_pDirectDraw` (Engine). Bản web cần một KDirectDraw/KCanvas shim cấp surface trong bộ nhớ (thuộc bước shim Engine/KWin32 sau). Tương tự, bên trong `GameInit()` vẫn còn các lời gọi Win32 chưa bọc (`GetModuleFileNameA`/`SetCurrentDirectoryA` :219, `SetWindowText` :230, `timeBeginPeriod` :360, DirectSound ở `m_Sound.Init`) và `LoadLibrary`/`GetProcAddress` nạp Represent2.dll trong `InitRepresentShell` (:176) — bản web phải liên kết tĩnh Represent2 thay vì nạp DLL. Đây là việc của bước 4 và bước liên kết, không phải bước 2.
- **Đồng bộ buffer:** contract yêu cầu JS upload đồng bộ trong lời gọi vì ngay sau đó canvas bị unlock và frame sau vẽ đè. Nếu bước JS sau này muốn upload bất đồng bộ (ví dụ qua `requestAnimationFrame` riêng) sẽ phải double-buffer phía C++ — hiện chưa có.
- **Resize:** `Reset()` nhánh web chỉ thay canvas; size mới được JS nhận ở lần `PtWebPresent` kế tiếp (JS phải tự tạo lại texture + canvas trang theo `width/height` mới). Chưa có kênh C++→JS riêng cho sự kiện resize/fullscreen; `bFullScreen` ở nhánh web bị bỏ qua (fullscreen là việc của JS qua Fullscreen API).
- **Hover/input:** tick web không tái hiện `GenerateMsgHoverMsg()` của `Run()` (WM_MOUSEHOVER tổng hợp) và chưa có đường đưa input JS vào `KMyApp::HandleInput` — `g_GetMainHWnd()` là NULL trên web nên các chỗ đọc `GetClientRect(g_GetMainHWnd(), ...)` trong `HandleInput` cần shim input ở bước sau.
- **Tab ẩn:** rAF dừng khi tab ẩn → game tạm dừng (kể cả Breathe mạng). Bản gốc chạy nền vẫn bơm mạng; nếu cần giữ kết nối khi ẩn tab phải tính thêm cơ chế (Web Worker / setTimeout fallback) ở bước mạng.
- **`Sleep(1)` trong `GameLoop`:** ở các lần gọi chưa đến tick/paint, `GameLoop` gọi `Sleep(1)` — dưới Emscripten không có Asyncify thì đây là busy-wait ngắn trong callback rAF; chấp nhận được ở 1 ms nhưng cần đo lại khi có bản build wasm thật.
