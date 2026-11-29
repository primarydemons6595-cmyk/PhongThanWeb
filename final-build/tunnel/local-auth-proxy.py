#!/usr/bin/env python3
# Local unauthenticated HTTP proxy on 127.0.0.1:18080 that forwards
# through the runtime egress proxy (which requires Basic auth).
# Exists so headless Chrome can use --proxy-server=http://127.0.0.1:18080
# (Chromium will not use credentials embedded in a --proxy-server URL).
import base64
import os
import socket
import threading
import urllib.parse

u = urllib.parse.urlparse(os.environ.get("HTTPS_PROXY", ""))
EGRESS_HOST = u.hostname
EGRESS_PORT = 3128
AUTH = base64.b64encode(
    f"{urllib.parse.unquote(u.username or '')}:{urllib.parse.unquote(u.password or '')}".encode()
).decode()
LISTEN = ("127.0.0.1", 18080)


def relay(a, b):
    try:
        while True:
            d = a.recv(65536)
            if not d:
                break
            b.sendall(d)
    except OSError:
        pass
    try:
        b.shutdown(socket.SHUT_WR)
    except OSError:
        pass


def read_headers(conn):
    buf = b""
    while b"\r\n\r\n" not in buf and len(buf) < 65536:
        d = conn.recv(4096)
        if not d:
            break
        buf += d
    return buf


def handle(conn):
    try:
        buf = read_headers(conn)
        if not buf:
            conn.close()
            return
        head, _, rest = buf.partition(b"\r\n\r\n")
        lines = head.split(b"\r\n")
        method, target, _ = lines[0].decode("utf-8", "replace").split(" ", 2)
        up = socket.create_connection((EGRESS_HOST, EGRESS_PORT), timeout=30)
        if method.upper() == "CONNECT":
            req = (
                f"CONNECT {target} HTTP/1.1\r\nHost: {target}\r\n"
                f"Proxy-Authorization: Basic {AUTH}\r\nProxy-Connection: Keep-Alive\r\n\r\n"
            )
            up.sendall(req.encode())
            rbuf = read_headers(up)
            status = rbuf.split(b"\r\n", 1)[0]
            if b" 200 " not in status:
                conn.sendall(b"HTTP/1.1 502 Bad Gateway\r\n\r\n")
                conn.close()
                up.close()
                return
            conn.sendall(b"HTTP/1.1 200 Connection Established\r\n\r\n")
            extra = rbuf.partition(b"\r\n\r\n")[2]
            if extra:
                conn.sendall(extra)
            if rest:
                up.sendall(rest)
        else:
            # plain HTTP proxy request: forward as-is + auth header
            newlines = [lines[0]]
            for ln in lines[1:]:
                if ln.lower().startswith(b"proxy-authorization:"):
                    continue
                newlines.append(ln)
            newlines.append(f"Proxy-Authorization: Basic {AUTH}".encode())
            up.sendall(b"\r\n".join(newlines) + b"\r\n\r\n" + rest)
        t1 = threading.Thread(target=relay, args=(conn, up), daemon=True)
        t2 = threading.Thread(target=relay, args=(up, conn), daemon=True)
        t1.start()
        t2.start()
        t1.join()
        t2.join()
    except OSError:
        pass
    finally:
        try:
            conn.close()
        except OSError:
            pass


def main():
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(LISTEN)
    srv.listen(64)
    print(f"local-auth-proxy listening on {LISTEN[0]}:{LISTEN[1]}", flush=True)
    while True:
        c, _ = srv.accept()
        threading.Thread(target=handle, args=(c,), daemon=True).start()


if __name__ == "__main__":
    main()
