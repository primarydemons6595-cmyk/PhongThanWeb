#!/bin/bash
# build-trial.sh — Bien dich thu bang Emscripten (syntax-only) cho port Web Phong Than.
# Buoc 4: KWin32 stub theo loi that. Moi TU chay rieng, log rieng trong logs/.
# Cach dung:  bash build-trial.sh [phase1|phase2|all]   (mac dinh: all)
# Yeu cau: da source emsdk_env.sh (script tu tim ~/workspace/tools/emsdk neu chua co em++).
set -u

HERE=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
SRC=$(CDPATH= cd -- "$HERE/../../work/PhongThanSource" && pwd)
LOGS="$HERE/logs"
mkdir -p "$LOGS"

if ! command -v em++ >/dev/null 2>&1; then
    if [ -f "$HOME/workspace/tools/emsdk/emsdk_env.sh" ]; then
        EMSDK_QUIET=1 . "$HOME/workspace/tools/emsdk/emsdk_env.sh" >/dev/null 2>&1
    fi
fi
if ! command -v em++ >/dev/null 2>&1; then
    echo "LOI: khong tim thay em++ (emsdk chua cai/activate?)" >&2
    exit 2
fi
echo "em++: $(command -v em++)"
em++ --version | head -1

ENG="$SRC/Sources/Engine"
# Include path lay tu Engine.dsp / Represent2.dsp / Rainbow.dsp / PhongThanClient.dsp
INC="-I$ENG/Src -I$ENG/Include -I$ENG -I$SRC/Headers -I$SRC/Sources/MultiServer/Common -I$SRC/Sources/Core/Src -I$SRC/Sources/Represent/Represent2 -I$SRC/Sources/MultiServer/Rainbow"
# _STANDALONE: tat __declspec(dllexport/import) cua ENGINE_API (KWin32.h:11-19),
# dung cho thu nghiem syntax cua Engine; khong doi code.
FLAGS="-fsyntax-only -std=gnu++98 -fdeclspec -D_STANDALONE -Wno-everything"

PHASE1="
Sources/Engine/Src/KDrawBase.cpp
Sources/Engine/Src/KColors.cpp
Sources/Engine/Src/KMemBase.cpp
Sources/Engine/Src/KStrBase.cpp
Sources/Engine/Src/KCanvas.cpp
Sources/Engine/Src/KDrawSprite.cpp
Sources/Engine/Src/KDrawSpriteAlpha.cpp
Sources/Engine/Src/KDrawBitmap.cpp
Sources/Engine/Src/KDrawBitmap16.cpp
Sources/Engine/Src/KDrawFont.cpp
Sources/Engine/Src/KDrawDotFont.cpp
Sources/Engine/Src/KDrawFade.cpp
"

PHASE2="
Sources/Represent/Represent2/KRepresentShell2.cpp
Sources/MultiServer/Rainbow/PtWebRelayClient.cpp
Sources/GameClient/PhongThanClient.cpp
"

run_list() {
    for tu in $@; do
        name=$(echo "$tu" | tr '/' '_')
        log="$LOGS/$name.log"
        # shellcheck disable=SC2086
        em++ $FLAGS $INC "$SRC/$tu" >"$log" 2>&1
        rc=$?
        nerr=$(grep -c 'error:' "$log" || true)
        echo "$tu -> rc=$rc errors=$nerr (log: logs/$name.log)"
    done
}

case "${1:-all}" in
    phase1) run_list $PHASE1 ;;
    phase2) run_list $PHASE2 ;;
    all)    run_list $PHASE1; run_list $PHASE2 ;;
    *) echo "dung: $0 [phase1|phase2|all]" >&2; exit 2 ;;
esac
