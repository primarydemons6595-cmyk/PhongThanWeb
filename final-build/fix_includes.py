#!/usr/bin/env python3
"""Create case-exact alias symlinks for #include spellings that failed,
based on build/logs/*.log fatal-error lines. Bare names go to stubs/;
relative names are created at the resolved location inside build-src.
Only creates symlinks; never edits file contents."""
import os, re, sys

FB = os.path.expanduser("~/workspace/phong-than-offline/web-port/final-build")
BS = os.path.join(FB, "build-src")
STUBS = os.path.join(FB, "stubs")
LOGS = os.path.join(FB, "build/logs")

# index: lowercase basename -> real path (first hit, prefer shallow)
index = {}
for root, dirs, files in os.walk(BS):
    dirs[:] = [d for d in dirs if not os.path.islink(os.path.join(root, d))]
    for f in files:
        key = f.lower()
        p = os.path.join(root, f)
        if key not in index or len(p) < len(index[key]):
            index[key] = p

pat = re.compile(r"^(.+?):\d+:(?:\d+:)? fatal error: '([^']+)' file not found", re.M)
made = 0
for log in os.listdir(LOGS):
    txt = open(os.path.join(LOGS, log), encoding="utf-8", errors="ignore").read()
    for includer, inc in pat.findall(txt):
        inc_clean = inc.replace("\\", "/")
        base = os.path.basename(inc_clean).lower()
        target = index.get(base)
        if not target:
            continue
        if "/" not in inc_clean:
            dst = os.path.join(STUBS, inc_clean)
            if not os.path.lexists(dst):
                os.symlink(target, dst); made += 1
        else:
            dst = os.path.normpath(os.path.join(os.path.dirname(includer), inc_clean))
            if not dst.startswith(BS):
                continue
            if not os.path.lexists(dst):
                os.makedirs(os.path.dirname(dst), exist_ok=True)
                os.symlink(target, dst); made += 1
print("aliases created:", made)
