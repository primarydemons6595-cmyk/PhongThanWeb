#!/bin/bash
# Kill any earlier test Chrome, relaunch headless Chrome (CDP 9222)
# routed through the runtime egress proxy so it can reach the
# public Pinggy tunnel URL like a client outside the VM.
for p in $(pgrep -f 'chrome-headless-shell'); do kill "$p" 2>/dev/null; done
sleep 2
setsid nohup ~/workspace/tools/chrome-headless/chrome-headless-shell-linux64/chrome-headless-shell \
  --remote-debugging-port=9222 --remote-debugging-address=127.0.0.1 \
  --no-sandbox --disable-dev-shm-usage \
  --proxy-server="http://127.0.0.1:18080" \
  --user-data-dir=/tmp/ptw-chrome-tunnel about:blank \
  > ~/workspace/phong-than-offline/web-port/final-build/tunnel/chrome-tunnel.log 2>&1 < /dev/null &
sleep 4
curl -s --max-time 5 http://127.0.0.1:9222/json/version | grep -o 'HeadlessChrome[^"]*' | head -1
