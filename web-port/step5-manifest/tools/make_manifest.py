#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
make_manifest.py — sinh manifest dữ liệu client web cho Phong Thần (bước 5 port Web).

Quét một cây dữ liệu client (dạng loose: Spr/, Ui/, data/*.pak, config.ini...)
và xuất manifest JSON đúng định dạng bản tham chiếu FS Seaweed:

    [[path, size, version], [path, size, version], ...]

- path: đường dẫn tương đối từ gốc cây, dùng "/", giữ nguyên hoa/thường.
- Thư mục cũng có mục riêng: [path + "/", 0] (chỉ 2 phần tử, không có version).
- File: [path, size_bytes, version].
- version: chuỗi base36 ngắn suy từ size + mtime của file trên đĩa:

      h = (size * 2654435761 + int(mtime) * 40503) mod 2**32
      version = base36(h)          # 1..7 ký tự [0-9a-z]

  Client web dùng version này làm khoá cache IndexedDB: file đổi (size hoặc
  mtime đổi) thì version đổi, client tải lại; không đổi thì dùng bản đã lưu.
  Đây là cùng ý tưởng "size + mtime từ serve.mjs" của FS Seaweed (version của
  họ dạng "tg50g8"); công thức cụ thể ở đây là của mình, đã ghi rõ để phía JS
  và verify_manifest.py dùng chung một nguồn (hàm file_version trong file này).

Sắp xếp: ổn định theo path (thứ tự byte tăng dần sau khi chuẩn hoá), thư mục
đứng ngay trước nội dung của nó vì "Ui/" < "Ui/..." theo thứ tự chuỗi.

Loại trừ mặc định (basename, fnmatch, không phân biệt hoa/thường) — các file
không bao giờ đưa lên web: file chạy Windows, thư viện, log, file tạm/backup:

    *.exe  *.exe.*  *.dll  *.dll.*  *.log  *.tmp  *.bak  *.old  *~
    .ds_store  thumbs.db

Ghi đè bằng --exclude PATTERN (cộng thêm), hoặc --no-default-excludes để tắt
danh sách mặc định. Thư mục bị loại toàn bộ bằng --exclude-dir NAME.

Chỉ dùng thư viện chuẩn. Chạy:
    python3 make_manifest.py <root> -o manifest.json
"""

import argparse
import fnmatch
import json
import os
import sys
import time

PAGE_SIZE = 16384  # 16 KB — dùng chung với make_hotlist.py

DEFAULT_EXCLUDES = [
    "*.exe", "*.exe.*",
    "*.dll", "*.dll.*",
    "*.log", "*.tmp", "*.bak", "*.old", "*~",
    ".ds_store", "thumbs.db",
]

_B36 = "0123456789abcdefghijklmnopqrstuvwxyz"


def base36(n):
    if n == 0:
        return "0"
    out = []
    while n:
        n, r = divmod(n, 36)
        out.append(_B36[r])
    return "".join(reversed(out))


def file_version(size, mtime):
    """Version của một file: base36 của hash(size, int(mtime)). Xem docstring đầu file."""
    h = (size * 2654435761 + int(mtime) * 40503) & 0xFFFFFFFF
    return base36(h)


def safe_relpath(rel):
    """Đường dẫn tương đối -> chuỗi ghi được vào JSON.

    Tên file trên đĩa có thể chứa byte không phải UTF-8 (ví dụ tên thư mục
    tiếng Trung mã GBK trong cây loose). os.fsdecode giữ byte đó dưới dạng
    surrogate; JSON không chứa được surrogate nên thay bằng U+FFFD và đếm lại
    ở tầng gọi (scan_tree trả kèm số mục bị thay) để báo cáo trung thực.
    Trả về (chuỗi_an_toàn, có_bị_thay_hay_không).
    """
    raw = rel.encode("utf-8", "surrogateescape")
    try:
        return raw.decode("utf-8"), False
    except UnicodeDecodeError:
        return raw.decode("utf-8", "replace"), True


def is_excluded(name, patterns):
    low = name.lower()
    return any(fnmatch.fnmatchcase(low, p.lower()) for p in patterns)


def scan_tree(root, exclude_patterns=DEFAULT_EXCLUDES, exclude_dirs=()):
    """Quét cây, trả về (entries, stats).

    entries: list các [path, size] cho thư mục / [path, size, version] cho file,
    đã sắp xếp ổn định theo path.
    """
    root = os.path.abspath(root)
    entries = []
    stats = {
        "files": 0,
        "dirs": 0,
        "total_bytes": 0,
        "excluded_files": 0,
        "excluded_dirs": 0,
        "non_utf8_names": 0,
        "errors": 0,
    }
    excl_dirs = {d.lower() for d in exclude_dirs}
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames.sort()
        # loại thư mục theo --exclude-dir
        kept = []
        for d in dirnames:
            if d.lower() in excl_dirs:
                stats["excluded_dirs"] += 1
            else:
                kept.append(d)
        dirnames[:] = kept
        for d in dirnames:
            rel = os.path.relpath(os.path.join(dirpath, d), root).replace(os.sep, "/")
            rel, bad = safe_relpath(rel)
            if bad:
                stats["non_utf8_names"] += 1
            entries.append([rel + "/", 0])
            stats["dirs"] += 1
        for name in sorted(filenames):
            if is_excluded(name, exclude_patterns):
                stats["excluded_files"] += 1
                continue
            full = os.path.join(dirpath, name)
            try:
                st = os.stat(full)
            except OSError:
                stats["errors"] += 1
                continue
            rel = os.path.relpath(full, root).replace(os.sep, "/")
            rel, bad = safe_relpath(rel)
            if bad:
                stats["non_utf8_names"] += 1
            entries.append([rel, st.st_size, file_version(st.st_size, st.st_mtime)])
            stats["files"] += 1
            stats["total_bytes"] += st.st_size
    entries.sort(key=lambda e: e[0])
    return entries, stats


def main(argv=None):
    ap = argparse.ArgumentParser(description="Sinh manifest JSON cho cây dữ liệu client web.")
    ap.add_argument("root", help="Thư mục gốc cây dữ liệu client (chỉ đọc)")
    ap.add_argument("-o", "--output", required=True, help="File manifest JSON đầu ra")
    ap.add_argument("--exclude", action="append", default=[],
                    help="Mẫu fnmatch (theo basename) loại thêm; dùng được nhiều lần")
    ap.add_argument("--exclude-dir", action="append", default=[],
                    help="Tên thư mục loại toàn bộ; dùng được nhiều lần")
    ap.add_argument("--no-default-excludes", action="store_true",
                    help="Tắt danh sách loại trừ mặc định (exe/dll/log/...)")
    args = ap.parse_args(argv)

    if not os.path.isdir(args.root):
        print("Lỗi: %s không phải thư mục" % args.root, file=sys.stderr)
        return 2

    patterns = ([] if args.no_default_excludes else list(DEFAULT_EXCLUDES)) + args.exclude
    t0 = time.time()
    entries, stats = scan_tree(args.root, patterns, args.exclude_dir)
    text = json.dumps(entries, ensure_ascii=False, separators=(",", ":"))
    with open(args.output, "w", encoding="utf-8") as f:
        f.write(text)
    dt = time.time() - t0
    manifest_bytes = len(text.encode("utf-8"))

    print("root           : %s" % os.path.abspath(args.root))
    print("manifest       : %s" % args.output)
    print("so muc (entries): %d  (file: %d, thu muc: %d)" % (len(entries), stats["files"], stats["dirs"]))
    print("tong dung luong: %d byte (%.1f MB)" % (stats["total_bytes"], stats["total_bytes"] / 1e6))
    print("dung luong manifest: %d byte (%.2f MB)" % (manifest_bytes, manifest_bytes / 1e6))
    print("bi loai (exclude): %d file, %d thu muc" % (stats["excluded_files"], stats["excluded_dirs"]))
    print("ten khong UTF-8 (da thay U+FFFD): %d" % stats["non_utf8_names"])
    print("loi doc stat   : %d" % stats["errors"])
    print("thoi gian chay : %.2f s" % dt)
    return 0


if __name__ == "__main__":
    sys.exit(main())
