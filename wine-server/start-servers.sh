#!/bin/bash
# Phong Than game-server cluster under Wine (classic 32-bit) + qemu-i386 via binfmt_misc.
# MUST run inside a single session: binfmt registration lives in this session's
# mount namespace, so all Wine processes are children of this script.
W=/home/hatch/workspace/phong-than-offline/wine-server
D="$W/wine-classic/wine-10.0-amd64"
LOG="$W/logs/supervisor.log"
STATUS="$W/logs/STATUS.txt"
mkdir -p "$W/logs"
exec >>"$LOG" 2>&1
echo "=== supervisor start $(date) pid=$$ ==="
echo "starting $(date)" > "$STATUS"

# 1) binfmt_misc -> qemu-i386 for i386 ELF
mount -t binfmt_misc none /proc/sys/fs/binfmt_misc 2>/dev/null
if [ ! -e /proc/sys/fs/binfmt_misc/register ]; then
  echo "FATAL: binfmt_misc register file missing"; echo "FATAL binfmt" > "$STATUS"; exit 1
fi
if [ ! -e /proc/sys/fs/binfmt_misc/qemu-i386 ]; then
  printf ':qemu-i386:M::\x7fELF\x01\x01\x01\x00\x00\x00\x00\x00\x00\x00\x00\x00\x02\x00\x03\x00:\xff\xff\xff\xff\xff\xfe\xff\x00\xff\xff\xff\xff\xff\xff\xff\xff\xfe\xff\xff\xff:%s:F' "$W/qemu10/usr/bin/qemu-i386" > /proc/sys/fs/binfmt_misc/register || { echo "FATAL: register failed"; exit 1; }
fi
echo "binfmt: $(cat /proc/sys/fs/binfmt_misc/qemu-i386 | head -1)"
/lib/ld-linux.so.2 --version | head -1 || { echo "FATAL: 32-bit loader test failed"; echo "FATAL loader" > "$STATUS"; exit 1; }
echo "32-bit loader OK"

# 2) Wine env (classic build, pure win32 prefix) + virtual display:
# the server exes are GUI apps (they create windows at startup); without an X
# driver Wine logs nodrv_CreateWindow and Goddess blocks forever.
for f in goddess bishop relay gameserver account; do
  [ -f "$W/logs/$f.log" ] && mv "$W/logs/$f.log" "$W/logs/$f.prev.log"
done
Xvfb :99 -screen 0 1024x768x16 -maxclients 1024 >>"$W/logs/xvfb.log" 2>&1 &
echo "xvfb pid $!"
sleep 2
export WINEPREFIX="$W/prefix32" WINEARCH=win32 WINEDEBUG=-all
export WINEDLLOVERRIDES="mscoree=d;mshtml=d" DISPLAY=:99
WINE="$D/bin/wine"
export QEMU_CPU=max

# 3) Prefix init (once)
if [ ! -d "$W/prefix32/drive_c" ]; then
  echo "--- wineboot --init (emulated, may take minutes) $(date) ---"
  "$WINE" wineboot --init
  echo "wineboot exit=$?"
fi
ls "$W/prefix32/drive_c" | head -3
"$WINE" cmd /c "echo CLASSIC32_OK" 2>&1 | grep -a CLASSIC32_OK && echo "wine 32-bit cmd OK" || echo "WARN: cmd test unclear"

# 4) Start servers in dependency order
cd "$W/run" || exit 1
: > "$W/logs/pids.txt"
start_svc() {
  local name="$1"; shift
  echo "--- starting $name $(date) ---"
  nohup "$WINE" "$@" >>"$W/logs/$name.log" 2>&1 &
  echo "$name $!" >> "$W/logs/pids.txt"
  echo "started $name pid $!"
}
wait_port() {
  local port="$1" tries="${2:-30}" i
  for i in $(seq 1 "$tries"); do
    if ss -tln 2>/dev/null | grep -q ":$port "; then echo "port $port LISTENING"; return 0; fi
    sleep 2
  done
  echo "port $port NOT listening after $((tries*2))s"; return 1
}
report() {
  {
    echo "updated $(date)"
    cat "$W/logs/pids.txt" 2>/dev/null
    echo "--- processes ---"
    pgrep -a -f 'Goddess|Bishop|GameServer|PhongThanRelay|PhongThanAccountServer' | grep -v grep | head -20
    echo "--- ports ---"
    ss -tlnp 2>/dev/null | grep -E ':(5001|5002|5003|5622|5632|6666) ' || echo "(none)"
  } > "$STATUS"
}

start_svc goddess Goddess.exe
wait_port 5001 200; report
start_svc bishop Bishop.exe
wait_port 5622 150; report
start_svc relay PhongThanRelay.exe
wait_port 5003 30; report
start_svc gameserver GameServer.exe
wait_port 6666 90; report
# AccountServer intentionally NOT started in this run: it is evaluated
# separately afterwards (MSSQL dependency), see REPORT.md.
echo "account server skipped this run (MSSQL evaluation separate)"
echo "=== all started $(date) ==="
cat "$STATUS"

# 5) Keep this session (and its binfmt namespace) alive; refresh status
while true; do sleep 120; report; done
