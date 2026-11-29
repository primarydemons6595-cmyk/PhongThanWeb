#!/usr/bin/env python3
"""Test relay-proxy.js with pure stdlib: TCP echo server + hand-rolled
WebSocket client. Proves byte-stream integrity both ways under split and
coalesced messages, and whitelist rejection.

Run: python3 test_proxy.py  (expects node in PATH)
"""
import base64
import os
import random
import socket
import struct
import subprocess
import sys
import threading
import time

PROXY_PORT = 18080
ECHO_PORTS = (5622, 6666)
HERE = os.path.dirname(os.path.abspath(__file__))
PROXY_JS = os.path.join(HERE, "..", "proxy", "relay-proxy.js")

results = []


def check(name, ok, extra=""):
    results.append((name, ok))
    print(("PASS" if ok else "FAIL"), name, extra)


# ---------------- TCP echo server (fake Bishop/GameServer) ----------------
def echo_server(port):
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", port))
    srv.listen(5)

    def handle(conn):
        try:
            while True:
                data = conn.recv(65536)
                if not data:
                    return
                # send back in tiny 7-byte chunks: forces the proxy to
                # emit many small WS frames (reverse-direction splitting)
                for i in range(0, len(data), 7):
                    conn.sendall(data[i:i + 7])
        except OSError:
            return

    while True:
        try:
            conn, _ = srv.accept()
        except OSError:
            return
        threading.Thread(target=handle, args=(conn,), daemon=True).start()


# ---------------- minimal WebSocket client (stdlib only) ----------------
class WsClient:
    def __init__(self, host_param, port_param, expect_status=101):
        self.sock = socket.create_connection(("127.0.0.1", PROXY_PORT), timeout=10)
        key = base64.b64encode(os.urandom(16)).decode()
        req = (
            f"GET /tcp?host={host_param}&port={port_param} HTTP/1.1\r\n"
            f"Host: 127.0.0.1:{PROXY_PORT}\r\n"
            "Upgrade: websocket\r\nConnection: Upgrade\r\n"
            f"Sec-WebSocket-Key: {key}\r\nSec-WebSocket-Version: 13\r\n\r\n"
        )
        self.sock.sendall(req.encode())
        resp = b""
        while b"\r\n\r\n" not in resp:
            chunk = self.sock.recv(4096)
            if not chunk:
                break
            resp += chunk
        self.status = int(resp.split(b" ", 2)[1]) if resp else 0
        self.leftover = resp.split(b"\r\n\r\n", 1)[1] if b"\r\n\r\n" in resp else b""
        assert self.status == expect_status, f"handshake status {self.status} != {expect_status}"

    def send_frame(self, opcode, payload, fin=True):
        mask = os.urandom(4)
        b0 = (0x80 if fin else 0) | opcode
        n = len(payload)
        if n < 126:
            hdr = struct.pack("BB", b0, 0x80 | n)
        elif n < 65536:
            hdr = struct.pack(">BBH", b0, 0x80 | 126, n)
        else:
            hdr = struct.pack(">BBQ", b0, 0x80 | 127, n)
        masked = bytes(b ^ mask[i & 3] for i, b in enumerate(payload))
        self.sock.sendall(hdr + mask + masked)

    def send_raw(self, data):
        self.sock.sendall(data)

    def frame_bytes(self, opcode, payload, fin=True):
        """Build one masked frame without sending (for coalescing tests)."""
        mask = os.urandom(4)
        b0 = (0x80 if fin else 0) | opcode
        n = len(payload)
        if n < 126:
            hdr = struct.pack("BB", b0, 0x80 | n)
        elif n < 65536:
            hdr = struct.pack(">BBH", b0, 0x80 | 126, n)
        else:
            hdr = struct.pack(">BBQ", b0, 0x80 | 127, n)
        masked = bytes(b ^ mask[i & 3] for i, b in enumerate(payload))
        return hdr + mask + masked

    def recv_stream(self, want, timeout=15.0):
        """Reassemble the byte stream from incoming WS frames."""
        buf = bytearray(self.leftover)
        self.leftover = b""
        out = bytearray()
        frag = bytearray()
        deadline = time.time() + timeout
        self.sock.settimeout(2.0)
        while len(out) < want and time.time() < deadline:
            # parse frames already buffered
            while len(buf) >= 2:
                b0, b1 = buf[0], buf[1]
                fin = bool(b0 & 0x80)
                opcode = b0 & 0x0F
                ln = b1 & 0x7F
                off = 2
                if ln == 126:
                    if len(buf) < 4: break
                    ln = struct.unpack(">H", buf[2:4])[0]; off = 4
                elif ln == 127:
                    if len(buf) < 10: break
                    ln = struct.unpack(">Q", buf[2:10])[0]; off = 10
                if len(buf) < off + ln: break
                payload = bytes(buf[off:off + ln])
                del buf[:off + ln]
                if opcode in (0x1, 0x2, 0x0):
                    frag += payload
                    if fin:
                        out += frag; frag = bytearray()
                elif opcode == 0x8:
                    return bytes(out)
                # ping/pong ignored for stream purposes
            if len(out) >= want:
                break
            try:
                chunk = self.sock.recv(65536)
            except socket.timeout:
                continue
            if not chunk:
                break
            buf += chunk
        return bytes(out)

    def close(self):
        try:
            self.send_frame(0x8, b"")
        except OSError:
            pass
        self.sock.close()


def main():
    for p in ECHO_PORTS:
        threading.Thread(target=echo_server, args=(p,), daemon=True).start()
    time.sleep(0.3)

    env = dict(os.environ)
    env.update({
        "PT_RELAY_LISTEN_HOST": "127.0.0.1",
        "PT_RELAY_LISTEN_PORT": str(PROXY_PORT),
        "PT_RELAY_TARGET_HOST": "127.0.0.1",
        "PT_RELAY_PORTS": "5622,6666",
    })
    proc = subprocess.Popen(["node", PROXY_JS], env=env,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    try:
        # wait for proxy to listen
        for _ in range(50):
            try:
                s = socket.create_connection(("127.0.0.1", PROXY_PORT), timeout=0.2)
                s.close(); break
            except OSError:
                time.sleep(0.1)
        rng = random.Random(1234)

        # (a1) one binary message, echo returns in 7-byte chunks
        data = bytes(rng.randrange(256) for _ in range(1000))
        ws = WsClient("127.0.0.1", 5622)
        ws.send_frame(0x2, data)
        got = ws.recv_stream(len(data))
        check("a1 single message 1000B, echo split into 7B frames", got == data,
              f"got {len(got)}B")
        ws.close()

        # (a2) fragmented WS message (fin=0 + continuation) + 1-byte messages
        data2 = bytes(rng.randrange(256) for _ in range(5000))
        ws = WsClient("127.0.0.1", 6666)
        ws.send_frame(0x2, data2[:2000], fin=False)
        ws.send_frame(0x0, data2[2000:], fin=True)
        for i in range(2000, 2100):  # will be sent after; adjust stream below
            pass
        got2 = ws.recv_stream(len(data2))
        check("a2 fragmented message 5000B reassembled", got2 == data2, f"got {len(got2)}B")
        # byte-at-a-time messages
        data3 = bytes(rng.randrange(256) for _ in range(256))
        for b in data3:
            ws.send_frame(0x2, bytes([b]))
        got3 = ws.recv_stream(len(data3))
        check("a3 256 one-byte messages keep order/content", got3 == data3,
              f"got {len(got3)}B")
        ws.close()

        # (a4) coalesced: three frames in ONE TCP write
        parts = [bytes(rng.randrange(256) for _ in range(n)) for n in (111, 2222, 333)]
        ws = WsClient("127.0.0.1", 5622)
        blob = b"".join(ws.frame_bytes(0x2, p) for p in parts)
        ws.send_raw(blob)
        want = b"".join(parts)
        got4 = ws.recv_stream(len(want))
        check("a4 three frames coalesced in one TCP segment", got4 == want,
              f"got {len(got4)}B want {len(want)}B")
        ws.close()

        # (a5) larger payload with 64-bit/16-bit frame lengths
        data5 = bytes(rng.randrange(256) for _ in range(200000))
        ws = WsClient("127.0.0.1", 5622)
        for i in range(0, len(data5), 16384):
            ws.send_frame(0x2, data5[i:i + 16384])
        got5 = ws.recv_stream(len(data5), timeout=30.0)
        check("a5 200000B in 16KiB messages", got5 == data5, f"got {len(got5)}B")
        ws.close()

        # (b) port outside whitelist
        try:
            WsClient("127.0.0.1", 5001)
            check("b port 5001 rejected", False)
        except AssertionError as e:
            check("b port 5001 rejected", "403" in str(e), str(e))

        # (c) foreign host
        try:
            WsClient("10.0.0.99", 5622)
            check("c foreign host rejected", False)
        except AssertionError as e:
            check("c foreign host rejected", "403" in str(e), str(e))

        # (c2) host name instead of configured IP also rejected
        try:
            WsClient("localhost", 5622)
            check("c2 host=localhost rejected (not exact match)", False)
        except AssertionError as e:
            check("c2 host=localhost rejected (not exact match)", "403" in str(e), str(e))
    finally:
        proc.terminate()
        try:
            out, _ = proc.communicate(timeout=5)
        except subprocess.TimeoutExpired:
            proc.kill(); out, _ = proc.communicate()
        print("--- proxy log ---")
        print(out)

    failed = [n for n, ok in results if not ok]
    print(f"TOTAL {len(results) - len(failed)}/{len(results)} passed")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
