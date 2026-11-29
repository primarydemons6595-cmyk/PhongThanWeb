#!/bin/bash
# One-shot consolidated evidence run: starts the cluster inside THIS session,
# records port/process/log evidence, then shuts everything down.
# Rationale: background process trees launched from agent exec sessions get
# reaped by the runtime after several minutes, so a persistent cluster is not
# possible from here; this script captures the proof in a single run.
W=/home/hatch/workspace/phong-than-offline/wine-server
D="$W/wine-classic/wine-10.0-amd64"
mkdir -p "$W/logs"
EV="$W/logs/run-once.log"
exec >"$EV" 2>&1
echo "=== run-once start $(date -u) ==="

mount -t binfmt_misc none /proc/sys/fs/binfmt_misc 2>/dev/null
if [ ! -e /proc/sys/fs/binfmt_misc/qemu-i386 ]; then
  printf ':qemu-i386:M::\x7fELF\x01\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\x03\x00:\xff\xff\xff\xff\xff\xfe\xff\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff:%s:F' "$W/qemu10/usr/bin/qemu-i386" > /proc/sys/fs/binfmt_misc/register
fi
echo "binfmt interpreter: $(grep -a interpreter /proc/sys/fs/binfmt_misc/qemu-i386)"
/lib/ld-linux.so.2 --version | head -1

Xvfb :99 -screen 0 1024x768x16 -maxclients 1024 >"$W/logs/xvfb-once.log" 2>&1 &
sleep 2

export WINEPREFIX="$W/prefix32" WINEARCH=win32 WINEDEBUG=-all
export WINEDLLOVERRIDES="mscoree=d;mshtml=d" DISPLAY=:99 QEMU_CPU=max
WINE="$D/bin/wine"
cd "$W/run" || exit 1

declare -A PID
start() { # name exe logfile
  "$WINE" "$2" >"$W/logs/once-$1.log" 2>&1 &
  PID[$1]=$!
  echo "started $1 pid ${PID[$1]} at $(date -u +%H:%M:%S)"
}
waitp() { # port tries
  local port=$1 n=$2 i
  for i in $(seq 1 "$n"); do
    ss -tln 2>/dev/null | grep -q ":$port " && { echo "port $port LISTENING (after ~$((i*2))s)"; return 0; }
    sleep 2
  done
  echo "port $port NOT listening after $((n*2))s"
}

# Console-subsystem servers first (proven to reach LISTENING in run #2)
start relay PhongThanRelay.exe
waitp 5003 30
start gameserver GameServer.exe
waitp 6666 75
# GUI-subsystem servers (known to stall in GUI init under qemu)
start goddess Goddess.exe
waitp 5001 60
start bishop Bishop.exe
waitp 5622 60

echo "--- final ss -tlnp ---"
ss -tlnp 2>/dev/null | grep -E ':(5001|5002|5003|5622|5632|6666) ' || echo "(no cluster ports)"
echo "--- process states ---"
for k in relay gameserver goddess bishop; do
  if kill -0 "${PID[$k]}" 2>/dev/null; then echo "$k pid ${PID[$k]} ALIVE"; else echo "$k pid ${PID[$k]} DEAD"; fi
done
echo "--- TCP probe 5003/6666 (connect + read up to 2s) ---"
python3 - <<'EOF'
import socket
for port in (5003, 6666, 5001, 5622):
    s = socket.socket(); s.settimeout(2)
    try:
        s.connect(("127.0.0.1", port))
        try:
            data = s.recv(64)
            print(port, "connect OK, recv:", data[:32].hex() if data else "(no banner)")
        except socket.timeout:
            print(port, "connect OK, no banner within 2s")
    except Exception as e:
        print(port, "connect FAILED:", e)
    finally:
        s.close()
EOF
echo "--- memory ---"; free -m | head -2
echo "=== run-once end $(date -u) — shutting cluster down ==="
for k in bishop goddess gameserver relay; do kill -9 "${PID[$k]}" 2>/dev/null; done
sleep 2
for p in /proc/[0-9]*; do
  pid=${p#/proc/}; exe=$(readlink "$p/exe" 2>/dev/null)
  case "$exe" in *qemu-i386*|*wineserver*|*Xvfb*) kill -9 "$pid" 2>/dev/null;; esac
done
echo "cleanup done"
