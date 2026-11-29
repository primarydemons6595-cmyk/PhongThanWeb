#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
make_hotlist.py — sinh hotlist prefetch cho client web Phong Thần (bước 5).

Hotlist là JSON danh sách theo THỨ TỰ LẦN ĐẦU CẦN, đúng định dạng tham chiếu
FS Seaweed (/game-hotlist):

    [[path, loai, [[trang_dau, trang_cuoi], ...]], ...]

- loai 1: cần NGUYÊN FILE (client fetch cả file, ví dụ config.ini).
- loai 0: file .pak đọc theo TRANG 16 KB qua HTTP Range; danh sách trang được
  gộp thành các khoảng liên tục [đầu, cuối] (kể cả hai đầu), ví dụ
  ["data/maps.pak", 0, [[0, 42]]] hay ["data/sound.pak", 0, [[0,0],[598,598]]].

Nguồn dữ liệu — NHẬT KÝ TRUY CẬP (hợp đồng với phía JS, xem README.md):
mỗi dòng là một lần client mở/đọc file, theo thứ tự thời gian, một trong hai dạng:

    path                                    (chỉ biết file được mở)
    path<TAB>offset<TAB>length             (biết cả đoạn byte đã đọc — pak)

Quy ước xử lý:
- Khử trùng lặp theo path, giữ thứ tự xuất hiện ĐẦU TIÊN của path.
- Dòng có offset/length trên file .pak: cộng các trang chạm tới
  (offset//16384 .. (offset+length-1)//16384) vào mục của path đó; các lần
  đọc sau vẫn cộng trang mới (prefetch phải đủ trang), chỉ thứ tự path là
  theo lần đầu.
- Dòng chỉ có path:
    + file .pak  -> loai 0 với trang 0 (client luôn đọc đầu pak trước;
      các trang khác sẽ tới từ các dòng có offset khi JS ghi đủ).
    + file thường -> loai 1 (nguyên file).
- Dòng có offset/length trên file KHÔNG phải .pak: vẫn tính loai 1
  (file lẻ được fetch nguyên file; offset chỉ để tham khảo trong log).

Chế độ --seed: khi chưa có nhật ký phiên chơi thật, sinh hotlist hạt giống từ
các file khởi động CÓ THẬT trong cây dữ liệu (--root), theo thứ tự:
    1. config.ini, package.ini
    2. settings/ (mọi file, sắp xếp theo path)
    3. font/ và Font/ (mọi file, sắp xếp theo path)
    4. data/font.pak nếu có (loai 1 như FS Seaweed: font cần nguyên pak sớm)
    5. Ui/ — chỉ các file có "login" trong đường dẫn (màn hình đăng nhập)
Quy ước loai trong seed: file <= 4 MB -> loai 1; file .pak lớn hơn -> loai 0
với [[0,0]] (trang đầu; phần còn lại để nhật ký thật bổ sung sau).

Chạy:
    python3 make_hotlist.py access.log -o hotlist.json
    python3 make_hotlist.py --seed --root <cay-du-lieu> -o hotlist.json
"""

import argparse
import json
import os
import sys

PAGE_SIZE = 16384  # 16 KB, khớp make_manifest.PAGE_SIZE và phía JS read_range
SEED_WHOLE_LIMIT = 4 * 1024 * 1024  # <= 4 MB trong seed -> lấy nguyên file


def pages_for_read(offset, length):
    """Đoạn byte [offset, offset+length) chạm các trang 16 KB nào."""
    if length <= 0:
        return []
    first = offset // PAGE_SIZE
    last = (offset + length - 1) // PAGE_SIZE
    return list(range(first, last + 1))


def merge_ranges(pages):
    """Tập trang -> các khoảng [đầu, cuối] liên tục, tăng dần."""
    if not pages:
        return []
    ps = sorted(set(pages))
    ranges = []
    start = prev = ps[0]
    for p in ps[1:]:
        if p == prev + 1:
            prev = p
        else:
            ranges.append([start, prev])
            start = prev = p
    ranges.append([start, prev])
    return ranges


def is_pak(path):
    return path.lower().endswith(".pak")


class HotlistBuilder:
    """Cộng dồn theo thứ tự lần đầu xuất hiện của path."""

    def __init__(self):
        self.order = []          # path theo thứ tự đầu tiên
        self.kind = {}           # path -> 0 (pak/trang) | 1 (nguyên file)
        self.pages = {}          # path -> set(trang) khi kind == 0

    def _ensure(self, path, kind):
        if path not in self.kind:
            self.order.append(path)
            self.kind[path] = kind
            self.pages[path] = set()

    def add_whole(self, path):
        self._ensure(path, 1)
        # đã là pak-theo-trang thì giữ nguyên chế độ trang (trang chính xác hơn)
        # file thường: giữ loai 1.

    def add_pages(self, path, pages):
        self._ensure(path, 0)
        self.kind[path] = 0
        self.pages[path].update(pages)

    def add_line(self, path, offset=None, length=None):
        path = path.strip().replace("\\", "/")
        if not path:
            return
        if is_pak(path):
            if offset is not None and length is not None:
                self.add_pages(path, pages_for_read(offset, length))
            else:
                self.add_pages(path, [0])
        else:
            self.add_whole(path)

    def build(self):
        out = []
        for path in self.order:
            if self.kind[path] == 1:
                out.append([path, 1, []])
            else:
                out.append([path, 0, merge_ranges(self.pages[path])])
        return out


def hotlist_from_log(lines):
    """lines: các dòng nhật ký (str). Trả về (hotlist, stats)."""
    b = HotlistBuilder()
    stats = {"lines": 0, "blank_or_comment": 0, "extended": 0, "bad": 0}
    for raw in lines:
        line = raw.rstrip("\n").rstrip("\r")
        if not line.strip() or line.lstrip().startswith("#"):
            stats["blank_or_comment"] += 1
            continue
        stats["lines"] += 1
        parts = line.split("\t")
        try:
            if len(parts) == 1:
                b.add_line(parts[0])
            elif len(parts) == 3:
                b.add_line(parts[0], int(parts[1]), int(parts[2]))
                stats["extended"] += 1
            else:
                stats["bad"] += 1
        except ValueError:
            stats["bad"] += 1
    return b.build(), stats


def hotlist_seed(root):
    """Hotlist hạt giống từ cây dữ liệu. Trả về (hotlist, stats). Chỉ lấy file có thật."""
    root = os.path.abspath(root)
    b = HotlistBuilder()
    stats = {"seed_files": 0, "missing_candidates": []}

    def rel(full):
        return os.path.relpath(full, root).replace(os.sep, "/")

    def add_file(full):
        r = rel(full)
        try:
            size = os.path.getsize(full)
        except OSError:
            return
        if is_pak(r) and size > SEED_WHOLE_LIMIT:
            b.add_pages(r, [0])
        else:
            b.add_whole(r)
        stats["seed_files"] += 1

    def add_dir_files(dirname, filt=None):
        base = os.path.join(root, dirname)
        if not os.path.isdir(base):
            return
        for dirpath, dirnames, filenames in os.walk(base):
            dirnames.sort()
            for name in sorted(filenames):
                full = os.path.join(dirpath, name)
                if filt and not filt(rel(full)):
                    continue
                add_file(full)

    for name in ("config.ini", "package.ini"):
        p = os.path.join(root, name)
        if os.path.isfile(p):
            add_file(p)
        else:
            stats["missing_candidates"].append(name)
    add_dir_files("settings")
    add_dir_files("font")
    add_dir_files("Font")
    fontpak = os.path.join(root, "data", "font.pak")
    if os.path.isfile(fontpak):
        b.add_whole(rel(fontpak))
        stats["seed_files"] += 1
    add_dir_files("Ui", filt=lambda r: "login" in r.lower())
    add_dir_files("ui", filt=lambda r: "login" in r.lower())
    return b.build(), stats


def main(argv=None):
    ap = argparse.ArgumentParser(description="Sinh hotlist prefetch từ nhật ký truy cập hoặc seed.")
    ap.add_argument("log", nargs="?", help="File nhật ký truy cập (mỗi dòng một path, hoặc path<TAB>offset<TAB>length)")
    ap.add_argument("--seed", action="store_true", help="Sinh hotlist hạt giống từ cây dữ liệu (cần --root)")
    ap.add_argument("--root", help="Thư mục gốc cây dữ liệu (cho --seed)")
    ap.add_argument("-o", "--output", required=True, help="File hotlist JSON đầu ra")
    args = ap.parse_args(argv)

    if args.seed:
        if not args.root or not os.path.isdir(args.root):
            print("Lỗi: --seed cần --root là thư mục dữ liệu có thật", file=sys.stderr)
            return 2
        hotlist, stats = hotlist_seed(args.root)
        print("che do         : seed tu cay %s" % os.path.abspath(args.root))
        print("file hat giong : %d" % stats["seed_files"])
        if stats["missing_candidates"]:
            print("khong co trong cay: %s" % ", ".join(stats["missing_candidates"]))
    else:
        if not args.log:
            print("Lỗi: cần file nhật ký, hoặc dùng --seed --root", file=sys.stderr)
            return 2
        with open(args.log, "r", encoding="utf-8", errors="replace") as f:
            hotlist, stats = hotlist_from_log(f)
        print("che do         : tu nhat ky %s" % args.log)
        print("dong hop le    : %d (mo rong co offset: %d, dong loi: %d, trong/comment: %d)"
              % (stats["lines"], stats["extended"], stats["bad"], stats["blank_or_comment"]))

    text = json.dumps(hotlist, ensure_ascii=False, separators=(",", ":"))
    with open(args.output, "w", encoding="utf-8") as f:
        f.write(text)
    npages = sum(sum(last - first + 1 for first, last in e[2]) for e in hotlist if e[1] == 0)
    print("muc hotlist    : %d (nguyen file: %d, pak theo trang: %d, tong so trang pak: %d)"
          % (len(hotlist), sum(1 for e in hotlist if e[1] == 1),
             sum(1 for e in hotlist if e[1] == 0), npages))
    print("hotlist        : %s (%d byte)" % (args.output, len(text.encode("utf-8"))))
    return 0


if __name__ == "__main__":
    sys.exit(main())
