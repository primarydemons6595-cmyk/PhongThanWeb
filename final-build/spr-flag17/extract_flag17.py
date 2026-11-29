#!/usr/bin/env python3
"""Extract flag-17 (TYPE_FRAME|TYPE_UCL) SPR entries from Kingsoft KPack files.

Finding (2026-11-29, verified against the user's own data + Engine source):
  * XPackFile.h defines XPACK_METHOD: TYPE_UCL = 0x01000000,
    TYPE_FRAME = 0x10000000. Flag 17 = 0x11 = TYPE_FRAME | TYPE_UCL.
  * Stored layout of a flag-17 entry is a normal SPR file whose FRAME DATA
    is UCL-compressed per frame (the Kingsoft aPLib-variant decoder in
    kpack_tool.py decodes these streams; it is the same stream the engine
    feeds to ucl_nrv2b_decompress_safe_8 in XPackFile.cpp).
      SPRHEAD (32 B) + palette (Colors*3 B) + SPROFFS table (Frames*8 B)
      + one UCL stream per frame, in frame order.
    In the STORED table, entries are XPackSprFrameInfo { long lCompressSize;
    long lSize } (Engine/Src/XPackFile.cpp), NOT SPROFFS offsets:
      lSize >= 0: frame is a UCL stream of lCompressSize bytes -> lSize bytes.
      lSize < 0:  frame stored RAW, lCompressSize == -lSize bytes.
    Frames follow sequentially from the end of the table. (Proven: for
    every single-frame entry tested, data_start + lCompressSize == stored
    length and data_start + lSize == index size; decoded frame headers
    match the sprite W/H and the RLE validates per KSpriteValidation.h.)
    A few entries (SPRHEAD.Reserved[0] == 4) report an index size 3072
    bytes larger than the reconstruction (4 extra 256-colour palettes
    counted in the index but absent from stored data and never read by
    the engine's TYPE_FRAME path); those are emitted with mode
    "frame-ucl+palettes" and the gap is recorded, not hidden.
  * A minority of flag-17 entries are stored RAW (stored == index size,
    normal offsets, RLE validates as-is) — e.g. incompressible frames.
  * Rebuilt file = header + palette + table rewritten with DECODED
    (cumulative) offsets + decoded frame data; its length must equal the
    index size and every frame must pass KSprIsValidIndexedRle.

Usage:
  python3 extract_flag17.py <pak...> -o <outdir>
Writes <hash08x>.spr per reconstructed entry plus manifest.csv
(hash, pak, size, stored, frames, W, H, mode, status, resolved_path).
Resolved paths (from --names, a namelist or reference harvest) are
recorded in manifest.csv but files are still written by hash; the v2
packager decides placement (loose path vs hash-named, cf. the pt_login
hash-named .spr files already in the web package).
"""
import argparse
import csv
import os
import struct
import sys

sys.path.insert(0, "/home/hatch/workspace/custom-skills/local-kpack-tools/bin")
from kpack_tool import PakFile, kcodec_decode, filename_to_id  # noqa: E402

SPRHEAD_SIZE = 32


def validate_indexed_rle(data, w, h, colors):
    """Port of KSprIsValidIndexedRle (Engine/Src/KSpriteValidation.h)."""
    pixels = w * h
    done = 0
    line = 0
    p = 0
    n = len(data)
    while done < pixels:
        if n - p < 2:
            return False
        run = data[p]
        alpha = data[p + 1]
        p += 2
        if run == 0 or run > pixels - done or run > w - line:
            return False
        if alpha != 0:
            if n - p < run:
                return False
            for i in range(run):
                if data[p + i] >= colors:
                    return False
            p += run
        done += run
        line += run
        if line == w:
            line = 0
    return line == 0 and done == pixels


def validate_truecolor_rle(data, w, h):
    """Port of KSprIsValidTrueColorRle."""
    pixels = w * h
    done = 0
    p = 0
    n = len(data)
    while done < pixels:
        if n - p < 2:
            return False
        run = data[p]
        alpha = data[p + 1]
        p += 2
        if run == 0 or run > pixels - done:
            return False
        if alpha != 0:
            if n - p < run * 3:
                return False
            p += run * 3
        done += run
    return True


def parse_spr_head(raw):
    if len(raw) < SPRHEAD_SIZE or raw[:3] != b"SPR":
        return None
    w, h, cx, cy, frames, colors, dirs, interval = struct.unpack_from(
        "<HHHHHHHH", raw, 4)
    return {"w": w, "h": h, "frames": frames, "colors": colors,
            "dirs": dirs}


def reconstruct(entry, raw, index_size):
    """Return (bytes, mode) or raise ValueError."""
    head = parse_spr_head(raw)
    if head is None:
        raise ValueError("not an SPR file")
    frames, colors = head["frames"], head["colors"]
    if frames == 0 or frames > 4096 or colors == 0 or colors > 256:
        raise ValueError(f"implausible header frames={frames} colors={colors}")
    reserved0 = struct.unpack_from("<H", raw, 20)[0]
    table_pos = SPRHEAD_SIZE + colors * 3
    data_start = table_pos + frames * 8
    if data_start > len(raw):
        raise ValueError("header/table runs past stored data")
    # Stored table entries are XPackSprFrameInfo { long lCompressSize;
    # long lSize } (Engine/Src/XPackFile.cpp), NOT SPROFFS offsets.
    # lSize < 0  => frame stored RAW, size -lSize, lCompressSize == -lSize.
    # lSize >= 0 => UCL stream of lCompressSize bytes decoding to lSize.
    # Frames follow sequentially from data_start (no per-frame offsets).
    table = [struct.unpack_from("<ii", raw, table_pos + i * 8)
             for i in range(frames)]

    # --- mode 1: every frame raw (stored == index size) ---
    pos = data_start
    out_frames = []
    new_table = []
    dec_off = 0
    all_raw = True
    for i, (clen, dlen) in enumerate(table):
        if dlen >= 0 or clen != -dlen or pos + clen > len(raw):
            all_raw = False
            break
        frame = raw[pos:pos + clen]
        fw, fh = struct.unpack_from("<HH", frame, 0)
        if not validate_indexed_rle(frame[8:], fw, fh, colors):
            all_raw = False
            break
        out_frames.append(frame)
        new_table.append((dec_off, clen))
        dec_off += clen
        pos += clen
    if all_raw and pos == len(raw) and len(raw) == index_size:
        # Stored bytes are the file, BUT the stored table holds
        # XPackSprFrameInfo (lCompressSize, negative lSize), not SPROFFS
        # offsets — a loose loader would read Length as a huge unsigned
        # number. Rewrite the table with decoded (cumulative) offsets.
        rebuilt = bytearray(raw[:table_pos])
        for off, ln in new_table:
            rebuilt += struct.pack("<II", off, ln)
        rebuilt += raw[data_start:]
        return bytes(rebuilt), "raw"

    # --- mode 2: per-frame UCL streams (lSize >= 0) / raw frames (lSize < 0) ---
    pos = data_start
    out_frames = []
    new_table = []
    dec_off = 0
    for i, (clen, dlen) in enumerate(table):
        if clen <= 0 or pos + clen > len(raw):
            raise ValueError(f"frame {i}: stream overruns stored data")
        if dlen < 0:
            # Raw frame: stored bytes are the frame itself.
            if clen != -dlen:
                raise ValueError(f"frame {i}: raw size mismatch "
                                 f"(stored {clen} != {-dlen})")
            out = raw[pos:pos + clen]
            if len(out) != -dlen:
                raise ValueError(f"frame {i}: short raw frame")
        else:
            try:
                out = kcodec_decode(raw[pos:pos + clen], dlen)
            except Exception as ex:
                raise ValueError(f"frame {i}: UCL decode failed: {ex}")
        fw, fh = struct.unpack_from("<HH", out, 0)
        body = out[8:]
        if not (validate_indexed_rle(body, fw, fh, colors)
                or validate_truecolor_rle(body, fw, fh)):
            raise ValueError(f"frame {i}: decoded RLE invalid "
                             f"(frame {fw}x{fh}, spr {head['w']}x{head['h']})")
        out_frames.append(out)
        new_table.append((dec_off, len(out)))
        dec_off += len(out)
        pos += clen
    if pos != len(raw):
        raise ValueError(f"trailing {len(raw) - pos} stored bytes after "
                         f"last frame stream")
    rebuilt = bytearray(raw[:table_pos])
    for off, ln in new_table:
        rebuilt += struct.pack("<II", off, ln)
    for out in out_frames:
        rebuilt += out
    if len(rebuilt) != index_size:
        # Entries with SPRHEAD.Reserved[0] == 4 carry 4 extra 256-colour
        # palettes (4*768 = 3072 bytes) in the pak index size that are not
        # present in the stored data and are never read by the engine's
        # TYPE_FRAME path (GetSprHeader/GetSprFrame use the per-frame
        # table only). Accept the reconstruction, flag it in the manifest.
        if (index_size - len(rebuilt)) == reserved0 * colors * 3:
            return bytes(rebuilt), "frame-ucl+palettes"
        raise ValueError(f"rebuilt size {len(rebuilt)} != index size "
                         f"{index_size}")
    return bytes(rebuilt), "frame-ucl"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paks", nargs="+")
    ap.add_argument("-o", "--outdir", required=True)
    ap.add_argument("--names", default=None,
                    help="optional name list (one path per line) to resolve hashes")
    args = ap.parse_args()

    name_by_hash = {}
    if args.names:
        for line in open(args.names, encoding="utf-8", errors="ignore"):
            name = line.strip().replace("/", "\\")
            if not name:
                continue
            try:
                name_by_hash.setdefault(filename_to_id(name), name)
                name_by_hash.setdefault(
                    filename_to_id(name.lstrip("\\")), name)
            except Exception:
                pass

    os.makedirs(args.outdir, exist_ok=True)
    rows = []
    for pak_path in args.paks:
        pak = PakFile(pak_path)
        pak_name = os.path.basename(pak_path)
        for e in pak.entries:
            if e.flags != 17:
                continue
            raw = pak.data[e.offset:e.offset + e.stored_size]
            status = "ok"
            mode = ""
            try:
                data, mode = reconstruct(e, raw, e.size)
                out_path = os.path.join(args.outdir, f"{e.name_id:08x}.spr")
                with open(out_path, "wb") as f:
                    f.write(data)
            except Exception as ex:
                status = f"FAIL: {ex}"
                mode = ""
            head = parse_spr_head(raw) or {}
            rows.append({
                "hash": f"{e.name_id:08x}", "pak": pak_name,
                "size": e.size, "stored": e.stored_size,
                "frames": head.get("frames", ""),
                "width": head.get("w", ""), "height": head.get("h", ""),
                "mode": mode, "status": status,
                "path": name_by_hash.get(e.name_id, ""),
            })
    with open(os.path.join(args.outdir, "manifest.csv"), "w",
              newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()) if rows else [])
        w.writeheader()
        w.writerows(rows)
    ok = sum(1 for r in rows if r["status"] == "ok")
    print(f"flag17 entries: {len(rows)}, reconstructed OK: {ok}, "
          f"failed: {len(rows) - ok}")
    for r in rows:
        if r["status"] != "ok":
            print("  FAIL", r["hash"], r["pak"], r["status"])


if __name__ == "__main__":
    main()
