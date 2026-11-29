#!/bin/bash
# compile_all.sh — compile every TU in build/tu-list.txt with emcc/em++ into
# build/obj/, one log per TU in build/logs/, status lines in build/status.txt.
# Usage: bash compile_all.sh [jobs]   (default 3) ; re-runnable: skips TUs whose
# .o exists and is newer than the source unless FORCE=1.
set -u
FB=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SRC="$FB/build-src"
JOBS=${1:-3}
mkdir -p "$FB/build/obj" "$FB/build/logs"

if ! command -v em++ >/dev/null 2>&1; then
    EMSDK_QUIET=1 . "$HOME/workspace/tools/emsdk/emsdk_env.sh" >/dev/null 2>&1
fi

S="$SRC/Sources"
INC="-I$FB/stubs
-I$S/Engine/Src -I$S/Engine/Include -I$S/Engine
-I$SRC/Headers
-I$S/Core/Src -I$S/Core
-I$S/GameClient -I$S/GameClient/Ui -I$S/GameClient/Ui/Elem -I$S/GameClient/Ui/UiCase -I$S/GameClient/NetConnect -I$S/GameClient/Embedded
-I$S/Represent -I$S/Represent/Represent2 -I$S/Represent/iRepresent -I$S/Represent/iRepresent/Font -I$S/Represent/iRepresent/Image
-I$S/MultiServer -I$S/MultiServer/Common -I$S/MultiServer/Rainbow -I$S/MultiServer/Heaven -I$S/MultiServer/Heaven/Interface -I$S/MultiServer/GameServer -I$S/MultiServer/Goddess
-I$S/Library/LuaLib/src -I$S/Library/LuaLib/src/baselib
-I$S/ExpandPackage2.0
-I$S"
CFLAGS="-std=gnu++98 -fdeclspec -fms-compatibility -fms-extensions -DPHONGTHAN_USE_MD5_PASSWORD -D_STANDALONE -Wno-everything -include $FB/stubs/ptweb_compat.h -ferror-limit=5 -O1"
export SRC FB INC CFLAGS

compile_one() {
    line="$1"
    rel=${line#*|}
    obj="$FB/build/obj/$(echo "$rel" | tr '/' '_').o"
    log="$FB/build/logs/$(echo "$rel" | tr '/' '_').log"
    if [ "${FORCE:-0}" != "1" ] && [ -f "$obj" ] && [ "$obj" -nt "$SRC/$rel" ]; then
        echo "SKIP $rel" >> "$FB/build/status.txt"; return 0
    fi
    group=${line%%|*}
    defs=""
    case "$group" in
        Engine) defs="" ;;
        Core)   defs="" ;;
    esac
    case "$rel" in
        *.c) emcc -c -std=gnu89 -fdeclspec -Wno-everything -ferror-limit=5 -O1 $INC "$SRC/$rel" -o "$obj" >"$log" 2>&1 ;;
        *)   em++ -c $CFLAGS $defs $INC "$SRC/$rel" -o "$obj" >"$log" 2>&1 ;;
    esac
    rc=$?
    nerr=$(grep -c 'error:' "$log" || true)
    echo "rc=$rc errors=$nerr $rel" >> "$FB/build/status.txt"
}
export -f compile_one

: > "$FB/build/status.txt"
grep -v '^$' "$FB/build/tu-list.txt" | xargs -d '\n' -P "$JOBS" -I{} bash -c 'compile_one "$@"' _ {}
echo "=== summary ==="
grep -c '^rc=0' "$FB/build/status.txt" || true
grep '^rc=' "$FB/build/status.txt" | grep -v '^rc=0' | wc -l
