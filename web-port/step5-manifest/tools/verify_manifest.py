#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
verify_manifest.py — kiểm tra lại manifest đối chiếu cây dữ liệu thật.

Đọc manifest JSON (định dạng của make_manifest.py), quét lại cây bằng CHÍNH
logic của make_manifest (import scan_tree + file_version từ cùng thư mục, nên
không thể lệch công thức), rồi so từng mục:

- mục trong manifest nhưng không có trên cây  -> thiếu (missing)
- mục trên cây nhưng không có trong manifest -> thừa (extra)
- size khác                                    -> sai size
- version khác (size khớp nhưng mtime đổi)     -> sai version

Mã thoát: 0 nếu khớp hoàn toàn, 1 nếu có sai lệch, 2 nếu lỗi tham số/đọc file.

Chạy:
    python3 verify_manifest.py <root> <manifest.json> [--max-report 20]
"""

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make_manifest import scan_tree, DEFAULT_EXCLUDES  # noqa: E402


def main(argv=None):
    ap = argparse.ArgumentParser(description="Kiểm tra manifest đối chiếu cây dữ liệu.")
    ap.add_argument("root", help="Thư mục gốc cây dữ liệu client")
    ap.add_argument("manifest", help="File manifest JSON cần kiểm tra")
    ap.add_argument("--exclude", action="append", default=[],
                    help="Mẫu loại thêm — phải khớp lúc sinh manifest")
    ap.add_argument("--exclude-dir", action="append", default=[],
                    help="Thư mục đã loại lúc sinh manifest")
    ap.add_argument("--no-default-excludes", action="store_true")
    ap.add_argument("--max-report", type=int, default=20,
                    help="Số ví dụ tối đa in cho mỗi loại sai lệch")
    args = ap.parse_args(argv)

    if not os.path.isdir(args.root):
        print("Lỗi: %s không phải thư mục" % args.root, file=sys.stderr)
        return 2
    try:
        with open(args.manifest, "r", encoding="utf-8") as f:
            manifest = json.load(f)
    except (OSError, ValueError) as e:
        print("Lỗi đọc manifest: %s" % e, file=sys.stderr)
        return 2

    patterns = ([] if args.no_default_excludes else list(DEFAULT_EXCLUDES)) + args.exclude
    expected_entries, _ = scan_tree(args.root, patterns, args.exclude_dir)
    expected = {e[0]: e for e in expected_entries}
    actual = {}
    for e in manifest:
        if isinstance(e, list) and e:
            actual[e[0]] = e

    missing, extra, bad_size, bad_version = [], [], [], []
    for path, exp in expected.items():
        act = actual.get(path)
        if act is None:
            missing.append(path)
            continue
        if len(exp) == 2:  # thư mục
            if len(act) != 2 or act[1] != 0:
                bad_size.append((path, exp, act))
            continue
        if len(act) != 3 or act[1] != exp[1]:
            bad_size.append((path, exp, act))
        elif act[2] != exp[2]:
            bad_version.append((path, exp, act))
    for path in actual:
        if path not in expected:
            extra.append(path)

    def show(title, items):
        if items:
            print("%s: %d" % (title, len(items)))
            for it in items[:args.max_report]:
                print("  - %s" % (it,))

    print("manifest       : %s (%d muc)" % (args.manifest, len(actual)))
    print("cay du lieu    : %s (%d muc mong doi)" % (os.path.abspath(args.root), len(expected)))
    show("THIEU (co tren cay, khong co trong manifest)", missing)
    show("THUA (co trong manifest, khong co tren cay)", extra)
    show("SAI SIZE", bad_size)
    show("SAI VERSION", bad_version)
    total_bad = len(missing) + len(extra) + len(bad_size) + len(bad_version)
    if total_bad == 0:
        print("KET QUA: KHOP HOAN TOAN — %d/%d muc dung (size + version)." % (len(expected), len(expected)))
        return 0
    print("KET QUA: %d muc sai/thieu/thua." % total_bad)
    return 1


if __name__ == "__main__":
    sys.exit(main())
