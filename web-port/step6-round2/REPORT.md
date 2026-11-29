# Báo cáo bước 6 (vòng 2) — Làm rõ 3 ẩn số: Lua, File IO, Âm thanh

Ngày: 2026-11-28. Source: `~/workspace/phong-than-offline/work/PhongThanSource/`.
Log kiểm chứng: `web-port/step6-round2/logs/` (lua-locate, lua-platform, lua-usage,
lua-emcc-summary, lua-emcc-errors, lua-emcc-fixed, lua-node-run, io-files-raw,
io-callsites, io-samples, io-category-counts, io-file-counts, sound-files, sound-api).
Thay đổi source ở bước 6: **chỉ thêm 1 file mới** `Sources/Engine/Src/PtWebSound.h`
(khai báo shim âm thanh, guarded, chưa file nào include) — không sửa file cũ nào nên
`backup/` trống. Hai sửa Lua ở mục 1 được kiểm chứng trên **bản sao trong /tmp**,
chưa áp vào source (ghi thành việc còn lại). Không commit/push.

---

## 1. LUA — Kết luận: dùng nguyên được cho wasm, chỉ cần 2 sửa một dòng

### 1.1 Lua thật ở đâu, phiên bản nào

- Cây Lua đầy đủ nằm ngay trong source: **`Sources/Library/LuaLib/src/`** (27 file `.c`
  theo `LuaLib.dsp`, gồm cả `baselib/`: lauxlib, lbaselib, ldblib, liolib, lmathlib,
  lstrlib) + `LuaExtend.c`. Không phải ThirdParty, không phải lib đóng — dù thư mục
  `Lib/` có `lualib.lib`/`LuaLibDll.dll` dựng sẵn cho build Windows.
- Header phía Engine (`Sources/Engine/Include/lua.h`, `LuaLib.h`) là **bản sao** của
  `LuaLib/src/lua.h` (diff 71 dòng, chỉ khác khối `LUA_API`/`__declspec`).
- **Phiên bản: Lua 4.0** — `lua.h:50: #define LUA_VERSION "Lua 4.0"`,
  `lua.h:108: lua_open(int stacksize)` (API đời 4.0, không có `luaL_newstate`),
  số là `double` (`llimits.h:39 LUA_NUM_TYPE double`).
- Đây là bản **Kingsoft đã sửa**: thêm họ hàm `Lua_SetTable_*FromId/FromName`,
  `Lua_GetValuesFromStack` (`lua.h:363-371`), macro `Lua_CompileBuffer/Lua_Execute/
  Lua_SafeBegin...`; và một hack debug trong `ldo.c:388` (ghi `c:\luaerror.txt` khi
  lỗi không hồi phục được — chính dòng này gây lỗi biên dịch clang, xem 1.3).
- Đường nạp script của game **không** phụ thuộc `lua_dofile`/fopen của Lua:
  `KLuaScript::LoadBuffer` (`Engine/Src/KLuaScript.cpp:552`), nạp từ bộ nhớ do
  KFile/KPakList đọc lên (`:609`). Các lib mở qua macro ở `LuaLib.h:325-329`
  (base, io, str, math, db).

### 1.2 Phụ thuộc nền tảng

- **Không có `__asm`/asm nào** trong toàn bộ LuaLib/src (rg = 0).
- Không include `windows.h`, không `_WIN32` (rg = 0).
- Cơ chế lỗi: `setjmp/longjmp` cổ điển (`ldo.c:6,350-409`) — Emscripten hỗ trợ
  setjmp/longjmp mặc định (bằng JS), đã chạy thật ở 1.3.
- Điểm chạm hệ điều hành duy nhất nằm ở **`baselib/liolib.c`**: `fopen/fread/fgets`
  trên stdin/stdout/file thường (`:177,200,220,358,583`), `system()` (`:506`),
  `tmpnam()` (`:523`), `getenv()` (`:530`); `popen` đã bị vô hiệu sẵn trong source
  (`:51 #define popen(x,y) NULL`). `ldo.c:262` `lua_dofile` cũng fopen — nhưng game
  không dùng đường này (1.1). Trên wasm: fopen → MEMFS của Emscripten (chạy được);
  `system()` trả 0/thất bại lặng; `tmpnam` có trong musl của Emscripten.
  => **Không cần tắt io lib để biên dịch**; chỉ cần quyết định chính sách lúc chạy:
  script game có dùng `io`/`execute` không — nếu có thì MEMFS lo phần file,
  `system()` coi như no-op. Giữ nguyên lib, không guard, ở vòng này.

### 1.3 Biên dịch thử THẬT bằng emcc 7.0.1

Lệnh: `emcc -c <file> -I. -Ibaselib -std=gnu89` cho **toàn bộ 26 file `.c`** tìm thấy
trong `LuaLib/src` (kể cả ngoài dsp). Log: `lua-emcc-summary.txt`, `lua-emcc-errors.txt`.

| Kết quả gốc | Số file |
|---|---|
| Đạt ngay | **24/26** |
| Không đạt | 2 (mỗi file đúng 1 lỗi, đều nhỏ) |

1. `LuaExtend.c:9` — `#include "Lua.h"` sai hoa/thường (file thật là `lua.h`);
   Windows không phân biệt nên sống sót tới nay, Linux/wasm chết. Sửa: 1 ký tự.
2. `ldo.c:388` — `if((FILE *)pFile = fopen("c:\\luaerror.txt","wa"))`: gán vào
   lvalue-cast, cú pháp riêng của VC6, clang báo `assignment to cast is illegal`.
   Chính là hack debug ở 1.1. Sửa: viết lại thành `pFile = fopen(...)` thường
   (và nên guard cả khối debug này cho web).

**Kiểm chứng sau sửa (trên bản sao /tmp, chưa đụng source):** loại `lua.c` (chương
trình thông dịch độc lập, có `main()` tại `lua.c:347` — trong build `.lib` của VC
nó không bị kéo vào, nhưng khi liên kết wasm phải loại tường minh), 25 file còn lại
biên dịch **25/25 đạt**, liên kết với một chương trình thử gọi
`lua_open + baselib/str/math open + lua_dobuffer("x=0 for i=1,100 do x=x+i end
print('sum='..x)")` và **chạy thật bằng node**: in `sum=5050`, `dobuffer=0`
(log `lua-node-run.txt`). Tức Lua 4.0 không chỉ biên dịch mà **chạy đúng trên wasm**,
kể cả đường setjmp của `lua_dobuffer`.

**Kết luận Lua:** dùng nguyên được. Việc cần làm khi tích hợp: (i) sửa 2 dòng trên
trong source (bọc guard hoặc sửa tương thích cả hai trình biên dịch), (ii) loại
`lua.c` và `ltests.c` (file test của Lua, dsp có liệt kê nhưng không cần cho game)
khỏi danh sách biên dịch wasm, (iii) khi liên kết thật nhớ `-fdeclspec` cho
`LuaLib.h` như bước 4 đã gặp (12 lỗi declspec nếu thiếu).

---

## 2. FILE IO — Kết luận: shim thật chỉ có 2 điểm; phần lớn "100 file" là log chẩn đoán

### 2.1 Số liệu thô (đã lưu log)

- rg `fopen|CreateFile` trên GameClient+Core+Engine+Represent: **116 file** có chuỗi
  khớp ở đâu đó (kể cả comment/ khai báo — đây là gốc con số "~100 file" của vòng 1).
- Chỉ **57 file** có ít nhất một **điểm gọi thật** (callsite), tổng **133 callsite**
  (`io-callsites.txt`). Phân loại 133 callsite đó (đọc mẫu từng nhóm, không phán
  từ tên hàm suông — `io-samples.txt`, `io-category-counts.txt`):

### 2.2 Bảng phân loại

| Nhóm | Callsite | File | Nội dung |
|---|---|---|---|
| **(a) Lớp trừu tượng — shim ở đây là đủ** | 10 | 4 | `Engine/Src/KFile.cpp` (fopen rb/wb+/ab — CreateFile đã bị comment bỏ trong chính source, nhánh `#ifndef WIN32` dùng fopen + hạ chữ thường), `Engine/Src/XPackFile.cpp:95` (CreateFile+ReadFile+SetFilePointer đọc pak), `Engine/Src/ZPackFile.cpp:9`, `Engine/Src/ZSPRPackFile.h:42` (định dạng pak SPR cũ, còn được `KImageRes.cpp` dùng) |
| **(b1) Log/trace chẩn đoán** (do quá trình phục hồi/offline của dự án thêm vào) | **91** | 34 | Toàn bộ là `fopen("*_diag.log"/"*_trace.log"/"*.csv", "a")` rải ở GameClient (Login, UiShell, UiBase...), Core (ScriptFuns, KProtocolProcess, KPlayer...), Engine (KPakFile spr_loader_errors.log), Represent2 (invalid_spr_frames.log), `KDebug.cpp` |
| **(b2) Kho lưu trữ thật** (tính năng offline nhúng) | 6 | 3 | `Core/Src/PhongThanNationStore.h`, `PhongThanAuctionStore.h`, `P0ItemMagicPersistence.h` — CreateFileA đọc/ghi file dữ liệu (ghi qua file tạm + thay thế) |
| **(b3) Harness kiểm thử** | 15 | 8 | Họ `P1*/P2*/LegacyDrop*/NativeDrop*/Rollout*` — giao thức file `.request/.result/.done/rollout-v1.approved` để test tự động; không thuộc gameplay phát hành |
| **(b-khác) Trực tiếp lẻ** | 6 | 6 | Xem 2.3 |
| **(c) Tool / không thuộc client web** | 5 | 3 | `Engine/Src/KPakMake.cpp` (tool đóng pak), `Engine/Src/md5.cpp` (main() độc lập, đọc argv), `Represent/D3DFrame/d3dtextr.cpp` (Represent3/D3D — bản web không dùng) |

### 2.3 Sáu điểm (b-khác), từng điểm một

- `GameClient/Ui/UiShell.cpp:132` — CreateFile chỉ để `GetFileTime` lấy chuỗi
  version file. Shim: trả mtime từ manifest, hoặc cho hàm trả FALSE (UI mất
  dòng version, không chết game).
- `Engine/Src/PtRelease.h:37` — `PtLocalFopen`: **đã là một điểm gián tiếp IO sẵn**
  của hệ PtSecure (mở file ảo trước, hụt mới fopen thật) — khi làm shim IO nên
  hợp nhất với điểm này thay vì thêm điểm mới.
- `GameClient/CCR32C.h:26` — fopen đọc file tính CRC; rg toàn GameClient **không
  thấy chỗ nào dùng** — coi như chết, không cần shim.
- `Engine/Src/KScanDir.cpp:45` — ghi file kết quả quét thư mục (wb): tính năng
  kiểu tool/quét tài nguyên, MEMFS nuốt được.
- `Core/Src/KObjSet.cpp:650` — ghi audit `treasury-object-variants.tsv`: bản chất
  là (b1) log chẩn đoán.
- `Core/Src/P2BlueDropRuntime.h:32` — đọc file cấu hình drop: thuộc họ harness
  (b3) về bản chất.

### 2.4 Chuỗi đọc dữ liệu thật của game (bằng chứng)

- Ini/config/UserData: `KIniFile` dùng **`KFile`** (`KIniFile.cpp:13,272,330`) —
  tức config.ini, Ui*.ini, UserData đều chảy qua KFile.
- Pak: `KPakList` giữ danh sách `XPackFile` (`KPakList.cpp:196`, `KPakList.h:38`);
  `KPakFile` bọc `KFile m_File` + XPackFile. Đọc loose qua KFile, đọc trong pak
  qua XPackFile — **đúng hai cửa**.

### 2.5 Danh sách điểm shim IO cuối cùng cần viết (chưa cài đặt ở bước này)

1. **KFile** (fopen rb/wb+/ab trên đường dẫn game) → MEMFS của Emscripten:
   file loose được vỏ JS nạp trước (fetch theo manifest của bước 5) hoặc tạo
   khi ghi; file ghi ra (UserData, ini) được vỏ JS đồng bộ xuống IndexedDB
   `phongthan-web-userdata` như FS Seaweed. KFile đã có nhánh `#ifndef WIN32`
   (fopen + lowercase path) nên khả năng cao **không phải sửa KFile** — việc
   nằm ở vỏ JS/MEMFS.
2. **XPackFile** (CreateFile/ReadFile/SetFilePointer tại `XPackFile.cpp:95,107,
   126,222`) → hàm import kiểu `ptw_js_read_range`: đọc trang 16 KB bằng HTTP
   Range trên file pak tĩnh, cache IndexedDB — đúng cách FS Seaweed làm và
   comment của họ cũng nêu tên XPackFile. Đây là điểm shim C++ thật duy nhất
   trong IO (cần thay 3 hàm Win32 bằng đọc qua import/đệm).
3. **ZPackFile/ZSPRPackFile** — cùng khuôn với XPackFile nếu bản phát hành còn
   pak SPR định dạng cũ (KImageRes còn dùng); xác minh theo cây dữ liệu phát
   hành trước khi viết.
4. **(b1) 91 callsite log** — không viết shim riêng: MEMFS mặc định của
   Emscripten nuốt được mọi fopen ghi; nếu muốn sạch, biên dịch web có thể
   định tuyến `/` ghi tạm. Khuyến nghị: để nguyên, không đụng code.
5. **(b2) 3 kho lưu trữ** — ghi qua MEMFS + cơ chế đồng bộ userdata ở điểm 1
   là đủ (chúng ghi file thường, có sẵn mẫu ghi-tạm-rồi-thay-thế tương thích
   MEMFS). Lưu ý đây là dữ liệu phía server-nhúng; chỉ liên quan bản web khi
   chạy chế độ offline nhúng trên trình duyệt.
6. **(b3) harness** — loại khỏi danh sách biên dịch web (như `lua.c`).

---

## 3. ÂM THANH — Kết luận: bề mặt DirectSound rất nhỏ; một điểm gãy thật là mp3lib.dll

### 3.1 Kiến trúc thật (đường client)

| Lớp | File | Vai trò |
|---|---|---|
| `KDirectSound` | `Engine/Src/KDSound.cpp/.h` | `DirectSoundCreate` (`:85,88`), `SetCooperativeLevel`, primary buffer + `SetFormat` — toàn bộ tầng thiết bị |
| `KWavSound` | `Engine/Src/KWavSound.cpp/.h` | SFX: mỗi wav một `IDirectSoundBuffer` (mảng `m_Buffer[]`), nạp PCM một lần bằng Lock/Unlock (`:77,86`), `DuplicateSoundBuffer` để phát chồng (`:93`), `GetStatus` tìm buffer rảnh (`:127`) |
| `KMusic` (gốc) | `Engine/Src/KMusic.cpp/.h` | Nhạc nền **streaming**: 1 secondary buffer + `IDirectSoundNotify` tại offset 0 và nửa buffer (`:232-235`), **thread riêng** (`KThread`, `:95`) chờ event rồi `HandleNotify` nạp lại từng nửa bằng Lock/Unlock (`ReadWaveData :398`) |
| `KWavMusic / KMp3Music / KMpgMusic / KMp4Audio` | cùng thư mục | Nguồn dữ liệu cho KMusic: wav thô; **MP3 giải mã bằng `mp3lib.dll` nạp động** — `LoadLibrary` + `GetProcAddress` 4 hàm `mp3_decode_head/init/info/data` (`KMp3Music.cpp:76-86`); `KMp4Audio : KMp3Music` |
| Điều khiển | `Core/Src/KMapMusic.cpp`, client `PhongThanClient.cpp:392,404,474` | `m_Sound.Init()`, `g_pMusic`, `SetMusicInterface` cho Core; volume qua macro đổi game-value → 1/100 dB (`GAMEVALUE_TO_HUNDREDTHS_OF_DECIBELS`) |

Định dạng: **SFX = WAV** (nạp nguyên PCM), **nhạc nền = MP3** (qua mp3lib.dll)
hoặc WAV stream. Bước 4 đã stub sẵn typedef `LPDIRECTSOUND/LPDIRECTSOUNDBUFFER`
trong nhánh Emscripten của `KWin32.h:267-270` — nhưng mới là typedef, chưa có
hành vi.

### 3.2 Toàn bộ API DirectSound thực dùng (đếm từ source)

Thiết bị: `DirectSoundCreate`, `SetCooperativeLevel`, `CreateSoundBuffer`,
`CreatePrimarySoundBuffer/SetFormat` (qua KDSound), `DuplicateSoundBuffer`.
Buffer: `Play`, `Stop`, `SetVolume`, `SetPan`, `SetCurrentPosition`,
`GetCurrentPosition`(trong KMusic), `GetStatus`, `Lock`, `Unlock`, `Restore`,
`QueryInterface(IDirectSoundNotify)` + `SetNotificationPositions`. **Không** dùng
3D buffer, effects, capture. Đây là bề mặt rất nhỏ so với DirectSound đầy đủ.

### 3.3 Bảng ánh xạ DirectSound → WebAudio

| DirectSound (đang dùng) | WebAudio tương đương | Ghi chú |
|---|---|---|
| `DirectSoundCreate` + `SetCooperativeLevel` | Tạo `AudioContext` (mẫu 48 kHz như FS Seaweed) | Phải resume sau cử chỉ người dùng đầu tiên; không có cooperative level |
| Primary buffer `SetFormat` | `AudioContext.sampleRate` + một `GainNode` master nối `destination` | Format do trình duyệt quyết định |
| `CreateSoundBuffer` (SFX, tĩnh) + `Lock/Unlock` nạp PCM | `AudioBuffer` tạo từ PCM (decode/copy vào buffer) | Nạp một lần lúc load, giống hệt vòng đời hiện tại |
| `DuplicateSoundBuffer` (phát chồng) | Không cần: mỗi lần phát tạo một `AudioBufferSourceNode` mới từ cùng `AudioBuffer` | WebAudio rẻ ở điểm này hơn DS |
| `Play(loop)` | `source.start()` + `source.loop` | |
| `Stop` / `GetStatus(DSBSTATUS_PLAYING)` | `source.stop()` / cờ trạng thái phía JS giữ | WebAudio không có query status — JS tự theo dõi onended |
| `SetVolume` (1/100 dB, -10000..0) | `GainNode.gain = 10^(dB/2000)` | Đổi đơn vị một chỗ ở shim |
| `SetPan` (1/100 dB) | `StereoPannerNode.pan` (ánh xạ dB → -1..1 theo công thức DS) | |
| `SetFrequency` | `source.playbackRate = freq / freqGốc` | |
| `SetCurrentPosition/GetCurrentPosition` | `currentTime` của context trừ mốc start; seek = stop + start(offset) | Không có seek tại chỗ |
| Streaming KMusic: notify 0/nửa + thread nạp | JS ring buffer + `ScriptProcessor` thay bằng **AudioWorklet** (FS Seaweed dùng worklet 120 ms), hoặc đơn giản hơn: giải mã toàn bộ bản nhạc thành `AudioBuffer` rồi loop | Hai lựa chọn: giữ mô hình streaming (sửa KMusic nhiều) hoặc bỏ streaming trên web (đơn giản, tốn RAM theo kích thước bản nhạc — MP3 nền thường vài MB, chấp nhận được) |
| `mp3lib.dll` (`mp3_decode_*`) | `AudioContext.decodeAudioData` — chính là lý do FS Seaweed có `ptw_js_mp3_convert` | **Bất đồng bộ**: không thay 1-1 vào `Mp3Decode()` đồng bộ theo chunk; phải chuyển sang "JS convert toàn file MP3 → PCM trước, KMusic đọc PCM như wav" |
| `Restore` (buffer lost) | Không có khái niệm tương đương | No-op |

### 3.4 Việc đã làm ở bước này

- Viết **`Sources/Engine/Src/PtWebSound.h`** (file mới, guarded `__EMSCRIPTEN__`,
  ngoài guard thì rỗng): khai báo các import `ptw_js_snd_*` (thiết bị, buffer
  tĩnh SFX, play/stop/status theo đơn vị 1/100 dB gốc, stream) theo đúng khuôn
  `PtWebPresent.h` của bước 2, kèm hợp đồng MP3 để ở dạng ghi chú chờ chốt
  đồng bộ/bất đồng bộ. Đã kiểm chứng: `em++ -fsyntax-only` (chế độ Emscripten)
  và `g++ -fsyntax-only` (chế độ thường) đều qua. **Chưa** cài đặt JS, **chưa**
  nối vào KDSound/KWavSound/KMusic.

---

## 4. DANH SÁCH VIỆC CÒN LẠI để tới bản web chạy được (theo thứ tự phụ thuộc)

**Nhóm A — Liên kết tĩnh & factory (chặn mọi build full client)**
1. Factory tĩnh cho Represent2: thay `LoadLibrary/GetProcAddress` trong
   `InitRepresentShell` (`PhongThanClient.cpp:176`) bằng liên kết tĩnh ở nhánh
   web (tồn đọng bước 2).
2. Factory tĩnh cho mạng: cho factory ở `NetConnectAgent.cpp:68-75` trả
   `CPtWebRelayClient` ở nhánh web thay `LoadLibrary("Rainbow.dll")` (tồn đọng
   bước 3; khuôn nhánh embedded đã có sẵn tại `:68`).
3. KCanvas surface bộ nhớ: nhánh web của `KCanvas::Init/LockCanvas` phải cấp
   surface RAM thay `g_pDirectDraw->CreateSurface` (tồn đọng bước 2/4) — điều
   kiện để `PtWebPresent` của bước 2 có buffer thật mà upload.
4. Hai guard `ddraw.h`/`windows.h` ngoài Engine còn sót (tồn đọng bước 4) +
   các lời gọi Win32 lẻ trong `GameInit()` (`GetModuleFileNameA`,
   `SetCurrentDirectoryA` :219, `SetWindowText` :230, `timeBeginPeriod` :360 —
   bước 2 đã liệt kê).

**Nhóm B — Vỏ JS & js-library (chưa có dòng nào)**
5. JS shell (trang + canvas + input chuột/phím/IME + fullscreen/resize) và
   `--js-library` cài đặt thật cho: `ptw_js_present` (bước 2 đã chốt contract),
   `ptw_js_relay_url` (bước 3 đã chốt contract + cài đặt mẫu trong test),
   `ptw_js_fetch_file`/`ptw_js_read_range` (hợp đồng nhật ký ở bước 5).
6. Đối chiếu lại 6 hàm WebSocket của Emscripten 7.0.1 khi viết glue thật
   (bước 3 dùng stub tự viết; API đã đổi qua các thế hệ).

**Nhóm C — IO (từ bước 6 này)**
7. Shim XPackFile → `ptw_js_read_range` (trang 16 KB, HTTP Range, cache
   IndexedDB) — điểm C++ thật duy nhất của IO (mục 2.5.2); KFile để nguyên
   nhờ MEMFS + vỏ JS nạp file loose theo manifest bước 5 và đồng bộ userdata
   xuống IndexedDB (mục 2.5.1). Áp 2 sửa Lua một dòng (mục 1.3) + loại
   `lua.c`/`ltests.c` khỏi build wasm.
8. Sinh hotlist thật từ một phiên chơi (pipeline bước 5 đã sẵn, đang chờ bản
   web chạy được end-to-end — phụ thuộc nhóm A+B).

**Nhóm D — Âm thanh (từ bước 6 này)**
9. Cài đặt shim âm thanh theo `PtWebSound.h` + bảng 3.3: guard đường
   `LoadLibrary("mp3lib.dll")` của KMp3Music cho web, chốt phương án MP3
   (JS convert toàn file → PCM) và phương án nhạc (bỏ streaming, loop
   AudioBuffer — khuyến nghị cho v1), cài JS phía WebAudio/AudioWorklet.

**Nhóm E — Build & đóng gói**
10. Build script full client bằng emsdk 7.0.1 (mở rộng `build-trial.sh` của
    bước 4 từ `-fsyntax-only` 15 TU thành liên kết toàn bộ: GameClient + Core
    client + Engine + Represent2 + Rainbow-relay + LuaLib 25 file), xử lý
    nốt các TU ngoài phạm vi bước 4 (phần còn lại của Core/GameClient chưa
    thử syntax lần nào).
11. Đóng gói cây phát hành sạch (loại Snapshot/flag/csv chẩn đoán — bước 5 đã
    ghi), dựng hosting Caddy/nginx + proxy `/tcp` của bước 3, kiểm tra Range
    206 trên server thật (bước 5 chưa kiểm chứng).

Thứ tự phụ thuộc: A → B → C7 (mới vào được world) → E10/E11 (đóng gói chạy
thật) → C8 (hotlist thật) → D (có tiếng sau cùng vẫn chơi được).
