#!/bin/bash
# Restart headless chrome fresh and navigate one test page.
PAT="chrome-headless-shell-linux64"
for p in $(pgrep -f "$PAT"); do kill $p 2>/dev/null; done
sleep 2
FB=~/workspace/phong-than-offline/web-port/final-build
BIN=~/workspace/tools/chrome-headless/chrome-headless-shell-linux64/chrome-headless-shell
setsid nohup $BIN --remote-debugging-port=9222 --no-sandbox about:blank > $FB/build/chrome.log 2>&1 < /dev/null &
sleep 2
curl -s -X PUT "http://127.0.0.1:9222/json/new?http://127.0.0.1:8931/client.html?probe=final" >/dev/null && echo navigated
