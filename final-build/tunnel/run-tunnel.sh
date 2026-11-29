#!/bin/bash
# Pinggy free tunnel supervisor for Phong Than Web (127.0.0.1:8931).
# SSH goes out through the runtime egress proxy via HTTP CONNECT
# (tsconnect.py ProxyCommand). Pinggy free sessions last ~60 min;
# on exit this loop reconnects after 5s (a NEW URL is issued each
# session and written to current-url.txt + pinggy.log).
TDIR="$HOME/workspace/phong-than-offline/web-port/final-build/tunnel"
while true; do
  echo "[tunnel] starting pinggy session at $(date -Is)" >> "$TDIR/pinggy.log"
  ssh -F none -p 443 \
    -o ProxyCommand="python3 $HOME/workspace/xyj-server-pc/tools/tsconnect.py %h %p" \
    -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
    -o ExitOnForwardFailure=yes -o ConnectTimeout=30 \
    -o ServerAliveInterval=15 -o ServerAliveCountMax=3 \
    -R0:localhost:8931 free.pinggy.io >> "$TDIR/pinggy.log" 2>&1 &
  SSHPID=$!
  # harvest URLs from this session's output
  for i in $(seq 1 40); do
    sleep 3
    URLS=$(grep -aoE 'https://[a-z0-9.-]+\.(free\.pinggy\.net|run\.pinggy-free\.link)' "$TDIR/pinggy.log" | tail -2)
    if [ -n "$URLS" ]; then echo "$URLS" > "$TDIR/current-url.txt"; break; fi
    kill -0 $SSHPID 2>/dev/null || break
  done
  wait $SSHPID
  echo "[tunnel] pinggy session ended rc=$? at $(date -Is), reconnecting in 5s" >> "$TDIR/pinggy.log"
  sleep 5
done
