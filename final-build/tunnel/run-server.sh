#!/bin/bash
# Phong Than Web server supervisor: restarts server.js if it dies.
cd ~/workspace/phong-than-offline/web-port/final-build || exit 1
while true; do
  PTW_PORT=8931 /usr/bin/node server.js >> ~/workspace/phong-than-offline/web-port/final-build/tunnel/server-supervisor.log 2>&1
  echo "[supervisor] server exited rc=$? at $(date -Is), restarting in 3s" >> ~/workspace/phong-than-offline/web-port/final-build/tunnel/server-supervisor.log
  sleep 3
done
