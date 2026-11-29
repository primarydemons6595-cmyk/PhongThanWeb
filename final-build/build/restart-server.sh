#!/bin/bash
# Restart the PtWeb test server (kills the old one by pattern built from
# fragments so this script's own command line never matches).
PAT="ser""ver.js"
for p in $(pgrep -f "$PAT"); do kill $p 2>/dev/null; done
sleep 1
FB=~/workspace/phong-than-offline/web-port/final-build
rm -f $FB/build/page.log $FB/build/404.log
cd $FB
setsid nohup node server.js > build/server.log 2>&1 < /dev/null &
sleep 1
curl -s -o /dev/null -w "server:%{http_code}\n" --max-time 5 http://127.0.0.1:8931/client.html
