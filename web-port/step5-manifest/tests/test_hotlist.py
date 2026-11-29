#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
test_hotlist.py — test nhỏ cho make_hotlist (bước 5).

Kiểm tra:
1. Khử trùng lặp giữ thứ tự lần đầu (file thường + pak).
2. Ánh xạ offset/length -> trang 16 KB tính đúng, kể cả đoạn đọc bắc qua
   nhiều trang và trang không liên tục (gộp khoảng, giữ khoảng rời).
3. Dòng chỉ có path trên pak -> loai 0, trang 0.
4. Dòng chỉ có path trên file thường -> loai 1.
5. Dòng lỗi (offset không phải số) bị đếm bad, không làm sập tool.
6. pages_for_read / merge_ranges ở biên: length 0, đoạn đúng 1 trang,
   đoạn bắt đầu giữa trang.

Chạy: python3 tests/test_hotlist.py  -> in ALL TESTS PASSED, mã thoát 0.
"""

import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from make_hotlist import hotlist_from_log, pages_for_read, merge_ranges, PAGE_SIZE  # noqa: E402

fails = []


def check(name, got, want):
    if got == want:
        print("ok   %s" % name)
    else:
        print("FAIL %s\n  got : %r\n  want: %r" % (name, got, want))
        fails.append(name)


# --- đơn vị: pages_for_read ---
check("1 trang tron", pages_for_read(0, PAGE_SIZE), [0])
check("giua trang", pages_for_read(100, 50), [0])
check("bac 2 trang", pages_for_read(PAGE_SIZE - 10, 20), [0, 1])
check("length 0", pages_for_read(12345, 0), [])
check("offset trang 6, dai 50000",
      pages_for_read(100000, 50000), [6, 7, 8, 9])

# --- đơn vị: merge_ranges ---
check("gop lien tuc", merge_ranges([0, 1, 2, 5, 6, 9]), [[0, 2], [5, 6], [9, 9]])
check("rong", merge_ranges([]), [])
check("trung lap + lon xon", merge_ranges([3, 1, 2, 2]), [[1, 3]])

# --- tích hợp: nhật ký mẫu ---
LOG = [
    "config.ini",
    "data/maps.pak\t0\t16384",            # trang 0
    "config.ini",                          # trùng -> bỏ
    "data/maps.pak\t16384\t100",          # trang 1
    "Ui/Ui3/login.ini",
    "data/maps.pak\t100000\t50000",       # trang 6..9
    "data/sound.pak",                      # chỉ path -> trang 0
    "Ui/Ui3/login.ini",                    # trùng -> bỏ
    "data/maps.pak",                       # chỉ path -> trang 0 (đã có)
    "font/16.fnt\t0\t999999",              # file thường có offset -> vẫn loai 1
    "# comment",
    "",
    "data/bad.pak\txxx\t10",               # dòng lỗi -> bad
]
hot, stats = hotlist_from_log(LOG)
want = [
    ["config.ini", 1, []],
    ["data/maps.pak", 0, [[0, 1], [6, 9]]],
    ["Ui/Ui3/login.ini", 1, []],
    ["data/sound.pak", 0, [[0, 0]]],
    ["font/16.fnt", 1, []],
]
check("hotlist tu log mau", hot, want)
check("stats lines", stats["lines"], 11)
check("stats extended", stats["extended"], 4)
check("stats bad", stats["bad"], 1)

print()
if fails:
    print("FAILED: %d ca" % len(fails))
    sys.exit(1)
print("ALL TESTS PASSED")
