// PtWebSound.h — Khai báo shim âm thanh Web (bước 6, vòng 2) — CHỈ KHAI BÁO, chưa cài đặt.
//
// Bản web không có DirectSound. Toàn bộ đường âm thanh của client đi qua 3 lớp:
//   KDirectSound (KDSound.cpp)  — DirectSoundCreate / primary buffer / SetFormat
//   KWavSound    (KWavSound.cpp) — SFX: CreateSoundBuffer + Lock/Unlock nạp PCM một lần,
//                                  DuplicateSoundBuffer để phát chồng, Play/Stop/SetVolume/SetPan
//   KMusic       (KMusic.cpp)   — nhạc nền streaming: secondary buffer + notify tại 0 và
//                                  nửa buffer, thread nạp lại từng nửa (Lock/Unlock);
//                                  KMp3Music giải mã MP3 bằng mp3lib.dll nạp động (LoadLibrary)
// Ánh xạ sang WebAudio nằm ở REPORT.md bước 6 (bảng DirectSound -> WebAudio).
//
// Quy ước như PtWebPresent.h (bước 2): phía C++ chỉ gọi các import ptw_js_* dưới đây;
// phía JS cung cấp qua --js-library. File này không được file nào include ở bước 6 —
// nối vào KDSound/KWavSound/KMusic là việc của bước cài đặt shim âm thanh.
// Build Win32/VC6: file này rỗng hoàn toàn (mọi nội dung nằm trong __EMSCRIPTEN__).

#ifndef PTWEB_SOUND_H
#define PTWEB_SOUND_H

#if defined(__EMSCRIPTEN__)

#ifdef __cplusplus
extern "C" {
#endif

// --- Thiết bị (thay DirectSoundCreate + primary buffer) ---
// Khởi tạo AudioContext (phải gọi sau một cử chỉ người dùng đầu tiên phía JS).
// Trả 1 nếu sẵn sàng, 0 nếu trình duyệt không có WebAudio — game chạy tiếp không tiếng.
int  ptw_js_snd_init(void);
void ptw_js_snd_exit(void);

// --- Buffer tĩnh cho SFX (thay CreateSoundBuffer + Lock/Unlock nạp một lần
//     + DuplicateSoundBuffer: JS giữ một AudioBuffer, mỗi lần phát tạo một
//     AudioBufferSourceNode mới nên không cần nhân bản buffer) ---
// pcm: con trỏ vào heap wasm, hợp lệ trong lúc gọi (JS sao chép ngay).
// Trả id buffer >= 0, hoặc -1 nếu lỗi.
int  ptw_js_snd_buffer_create(const void* pcm, int nBytes,
                              int nSampleRate, int nChannels, int nBitsPerSample);
// volumeDb100 / panDb100: đơn vị 1/100 dB như DirectSound (DSBVOLUME_MIN..0,
// DSBFREQUENCY gốc truyền qua nFreqHz; 0 = giữ tần số gốc của buffer).
void ptw_js_snd_play(int nId, int bLoop, int nVolumeDb100, int nPanDb100, int nFreqHz);
void ptw_js_snd_stop(int nId);
// Trả 1 nếu đang phát (thay GetStatus & DSBSTATUS_PLAYING), 0 nếu không.
int  ptw_js_snd_is_playing(int nId);
void ptw_js_snd_buffer_destroy(int nId);

// --- Buffer streaming cho nhạc nền (thay secondary buffer + IDirectSoundNotify:
//     KMusic vẫn nạp PCM theo 2 nửa; JS duy trì một ring buffer WebAudio và tự
//     lên lịch, không cần notify/event — HandleNotify phía C++ gọi write khi
//     tới lượt nạp, JS trả số byte đã nhận) ---
int  ptw_js_snd_stream_create(int nSampleRate, int nChannels, int nBitsPerSample);
int  ptw_js_snd_stream_write(int nId, const void* pcm, int nBytes);
void ptw_js_snd_stream_play(int nId, int nVolumeDb100);
void ptw_js_snd_stream_stop(int nId);
void ptw_js_snd_stream_destroy(int nId);

// --- MP3 (thay mp3lib.dll nạp động của KMp3Music) ---
// WebAudio decodeAudioData là BẤT ĐỒNG BỘ nên không thay 1-1 cho mp3_decode_data
// theo chunk của KMp3Music. Hợp đồng đề xuất (giống hàm ptw mp3_convert của
// FS Seaweed): JS chuyển toàn bộ file MP3 -> PCM thô một lần lúc mở nhạc,
// sau đó KMp3Music đọc PCM như KWavMusic. Khai báo chi tiết để ở bước cài đặt,
// khi đã chốt đồng bộ/bất đồng bộ với vòng lặp chính.

#ifdef __cplusplus
}
#endif

#endif // __EMSCRIPTEN__

#endif // PTWEB_SOUND_H
