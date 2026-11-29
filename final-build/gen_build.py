#!/usr/bin/env python3
"""Generate TU list + include paths for the Emscripten full-client build.
Reads the .dsp files (client targets only), resolves SOURCE= entries,
filters out server/tools/test-harness TUs, writes build/tu-list.txt with
lines: <group>|<relative source path>
"""
import re, os, json, sys

SRC = os.path.expanduser("~/workspace/phong-than-offline/work/PhongThanSource")
FB = os.path.expanduser("~/workspace/phong-than-offline/web-port/final-build")

DSPS = {
    "GameClient": "Sources/GameClient/PhongThanClient.dsp",
    "Core": "Sources/Core/Core.dsp",
    "Engine": "Sources/Engine/Engine.dsp",
    "Represent2": "Sources/Represent/Represent2/Represent2.dsp",
    "iRepresent": "Sources/Represent/iRepresent/iRepresent.dsp",
    "Rainbow": "Sources/MultiServer/Rainbow/Rainbow.dsp",
    "Common": "Sources/MultiServer/Common/Common.dsp",
    "LuaLib": "Sources/Library/LuaLib/LuaLib.dsp",
}

# Extra TUs not in any .dsp but required by the web port (from phases A/C).
EXTRA = [
    ("Rainbow", "Sources/MultiServer/Rainbow/PtWebRelayClient.cpp"),
    ("GameClient", "Sources/GameClient/Embedded/PtEmbeddedTransport.cpp"),  # may be dropped if it fails/needs server bits; linker decides via archive
]

EXCLUDE_BASENAMES = {
    "lua.c", "ltests.c",          # Lua standalone interpreter + test harness (step6)
    "md5.cpp",                    # standalone main() tool (step6 IO cat. c) -- re-added if referenced
}
EXCLUDE_PATTERNS = [
    re.compile(r"(^|/)(P1|P2|LegacyDrop|NativeDrop|Rollout)[^/]*\.(cpp|c)$"),  # test harnesses (step6 b3)
    re.compile(r"KPakMake\.cpp$"),  # pak-making tool
    re.compile(r"CoreServerShell\.cpp$"),  # server shell, not the client
]

def dsp_sources(dsp_rel):
    txt = open(os.path.join(SRC, dsp_rel), encoding="utf-8", errors="ignore").read()
    base = os.path.dirname(dsp_rel)
    out = []
    for s in re.findall(r"SOURCE=([^\s]+\.(?:cpp|c))", txt):
        s = s.replace("\\", "/")
        p = os.path.normpath(os.path.join(base, s))
        out.append(p)
    return out

CASE_INDEX = {}
def build_case_index():
    for root, _dirs, files in os.walk(os.path.join(SRC, "Sources")):
        for fn in files:
            rel = os.path.relpath(os.path.join(root, fn), SRC)
            CASE_INDEX.setdefault(rel.lower(), rel)
    for root, _dirs, files in os.walk(os.path.join(SRC, "Headers")):
        for fn in files:
            rel = os.path.relpath(os.path.join(root, fn), SRC)
            CASE_INDEX.setdefault(rel.lower(), rel)

def resolve_case(rel):
    if os.path.isfile(os.path.join(SRC, rel)):
        return rel
    return CASE_INDEX.get(rel.lower(), rel)

def main():
    build_case_index()
    os.makedirs(os.path.join(FB, "build"), exist_ok=True)
    lines, excluded = [], []
    seen = set()
    for group, dsp in DSPS.items():
        for rel in (resolve_case(r) for r in dsp_sources(dsp)):
            if rel in seen:
                continue
            seen.add(rel)
            base = os.path.basename(rel)
            if base in EXCLUDE_BASENAMES or any(p.search(rel) for p in EXCLUDE_PATTERNS):
                excluded.append(rel)
                continue
            if not os.path.isfile(os.path.join(SRC, rel)):
                excluded.append(rel + "  [MISSING ON DISK]")
                continue
            lines.append(f"{group}|{rel}")
    for group, rel in EXTRA:
        if rel not in seen and os.path.isfile(os.path.join(SRC, rel)):
            seen.add(rel)
            lines.append(f"{group}|{rel}")
    with open(os.path.join(FB, "build/tu-list.txt"), "w") as f:
        f.write("\n".join(lines) + "\n")
    with open(os.path.join(FB, "build/tu-excluded.txt"), "w") as f:
        f.write("\n".join(excluded) + "\n")
    print(f"TUs to build: {len(lines)}; excluded: {len(excluded)}")
    from collections import Counter
    print(Counter(l.split("|")[0] for l in lines))

if __name__ == "__main__":
    main()
