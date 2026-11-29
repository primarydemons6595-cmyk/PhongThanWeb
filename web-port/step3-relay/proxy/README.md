# Proxy WebSocket → TCP (bước 3 port Web)

Proxy nhỏ bằng Node.js thuần thư viện chuẩn (`http`/`net`/`crypto`), tự cài
đặt phần tối thiểu của RFC 6455 cho frame binary — không phụ thuộc gói npm nào.

## Vai trò

Trình duyệt không mở được TCP thô, nên client web (wasm) mở một WebSocket tới

```
wss://<domain>/tcp?host=<ip-server-game>&port=<5622|6666>
```

proxy này nhận WebSocket đó, mở một TCP socket tới server game gốc và chở
byte thô hai chiều, nguyên vẹn, theo đúng thứ tự. Mã hoá Rainbow (cipher
header + KSG) nằm end-to-end giữa client và server game, proxy không hiểu
và không đụng vào.

## Chống open proxy (bắt buộc, đã có trong code)

- Tham số `host` trong request **phải bằng đúng** `PT_RELAY_TARGET_HOST`
  đã cấu hình; khác → HTTP 403 trước khi bắt tay WebSocket xong.
- Tham số `port` phải thuộc `PT_RELAY_PORTS` (mặc định `5622,6666`);
  ngoài danh sách → 403.
- Giới hạn: kích thước message tối đa, số kết nối đồng thời, tốc độ
  byte/giây mỗi kết nối, timeout khi không hoạt động.

## Cấu hình (biến môi trường)

| Biến | Mặc định | Ý nghĩa |
|---|---|---|
| `PT_RELAY_LISTEN_HOST` | `127.0.0.1` | Địa chỉ bind của proxy |
| `PT_RELAY_LISTEN_PORT` | `8080` | Cổng bind của proxy |
| `PT_RELAY_TARGET_HOST` | `127.0.0.1` | Host đích duy nhất được phép (IP server game) |
| `PT_RELAY_PORTS` | `5622,6666` | Các cổng đích được phép, cách nhau dấu phẩy |
| `PT_RELAY_MAX_MESSAGE` | `2097152` | Message WebSocket tối đa (byte) |
| `PT_RELAY_MAX_CONN` | `200` | Số kết nối đồng thời tối đa |
| `PT_RELAY_RATE_BPS` | `5242880` | Tốc độ tối đa mỗi kết nối (byte/giây, 0 = tắt) |
| `PT_RELAY_IDLE_MS` | `120000` | Timeout không hoạt động (ms, 0 = tắt) |

## Chạy

```sh
PT_RELAY_TARGET_HOST=125.253.114.252 node relay-proxy.js
```

## Đặt sau Caddy (wss như FS Seaweed)

Proxy chỉ nghe HTTP thuần ở localhost; TLS do reverse proxy phía trước
kết thúc. Ví dụ Caddyfile (chỉ route `/tcp` được chuyển tới proxy, phần
còn lại là site tĩnh):

```caddyfile
choi.example.fun {
    handle /tcp {
        reverse_proxy 127.0.0.1:8080
    }
    handle {
        root * /srv/phongthan-web
        file_server
    }
}
```

Khi đó client dùng `wss://choi.example.fun/tcp?host=...&port=...` — đúng
dạng hàm JS `ptw_js_relay_url(host, port)` trong `PtWebRelayClient.h` sinh ra.

## Test

Xem `../tests/test_proxy.py` — test tự động bằng Python thư viện chuẩn:
echo qua proxy với message bị chia/gộp, port ngoài whitelist, host lạ.
