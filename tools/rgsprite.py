#!/usr/bin/env python3
"""rgsprite - pixel-art toolkit for Retro Gadgets sprite sheets (stdlib only).

Sprites are edited as TEXT (one character per pixel + a palette), which makes
them easy to write, diff and review. The tool converts text <-> PNG, previews
sheets at large scale with a cell grid, and pastes sprites into sheet cells.

Commands (run `python -I tools/rgsprite.py <cmd> -h` for details):
  info     PNG [--cell WxH]                 size, palette, used cells
  preview  PNG -o OUT [--scale N] [--cell WxH]   enlarged PNG with grid (to look at)
  extract  PNG --cell WxH --at X,Y [--count N] [--palette P] [-o SPEC]
  render   SPEC -o OUT.png                  text sprite -> PNG (frames side by side)
  place    SHEET SPRITE --cell WxH --at X,Y -o OUT [--force]
  palette  PNG [PNG ...] [-o OUT]           union of colours as a palette block
  check    SPEC [--palette P]               validate a spec (sizes, unknown chars, colours)

Spec format (*.spr):
  # comment
  palette:
    . = transparent
    k = #101820
    r = #c0392b
  frame:            # optional name after the colon, e.g. "frame: idle1"
  ..kk..
  .krrk.
  frame:
  ...
All frames must have the same size; `render` lays them out left to right.
A palette may also come from a separate file passed with --palette (same
`palette:` block syntax); entries in the spec override it.
"""
import argparse
import struct
import sys
import zlib

PNG_SIG = b"\x89PNG\r\n\x1a\n"
TRANSPARENT = (0, 0, 0, 0)


# ---------------------------------------------------------------- PNG I/O

def read_png(path):
    """Return (width, height, pixels) with pixels as rows of RGBA tuples."""
    data = open(path, "rb").read()
    if data[:8] != PNG_SIG:
        sys.exit(f"{path}: not a PNG")
    pos, idat, plte, trns = 8, b"", None, None
    w = h = bd = ct = il = None
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        ctype = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + n]
        pos += 12 + n
        if ctype == b"IHDR":
            w, h, bd, ct, _, _, il = struct.unpack(">IIBBBBB", body)
        elif ctype == b"PLTE":
            plte = [tuple(body[i:i + 3]) for i in range(0, len(body), 3)]
        elif ctype == b"tRNS":
            trns = body
        elif ctype == b"IDAT":
            idat += body
        elif ctype == b"IEND":
            break
    if il:
        sys.exit(f"{path}: interlaced PNG not supported")
    channels = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ct]
    if bd != 8 and not (ct in (0, 3) and bd in (1, 2, 4)):
        sys.exit(f"{path}: bit depth {bd} for colour type {ct} not supported")
    bits_pp = channels * bd
    stride = (w * bits_pp + 7) // 8
    bpp = max(1, bits_pp // 8)
    raw = zlib.decompress(idat)
    rows, prev, i = [], bytearray(stride), 0
    for _ in range(h):
        f = raw[i]
        line = bytearray(raw[i + 1:i + 1 + stride])
        i += 1 + stride
        for x in range(stride):
            a = line[x - bpp] if x >= bpp else 0
            b = prev[x]
            c = prev[x - bpp] if x >= bpp else 0
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + b) & 255
            elif f == 3:
                line[x] = (line[x] + ((a + b) >> 1)) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[x] = (line[x] + pr) & 255
        rows.append(line)
        prev = line
    pixels = []
    for line in rows:
        row = []
        if bd < 8:
            vals = []
            for byte in line:
                for s in range(8 - bd, -1, -bd):
                    vals.append((byte >> s) & ((1 << bd) - 1))
            vals = vals[:w]
        for x in range(w):
            if ct == 6:
                row.append(tuple(line[x * 4:x * 4 + 4]))
            elif ct == 2:
                r, g, b = line[x * 3:x * 3 + 3]
                row.append((r, g, b, 255))
            elif ct == 4:
                v, a = line[x * 2:x * 2 + 2]
                row.append((v, v, v, a))
            elif ct == 0:
                v = vals[x] if bd < 8 else line[x]
                v = v * 255 // ((1 << bd) - 1)
                row.append((v, v, v, 255))
            else:  # indexed
                idx = vals[x] if bd < 8 else line[x]
                r, g, b = plte[idx]
                a = trns[idx] if trns and idx < len(trns) else 255
                row.append((r, g, b, a))
        pixels.append(row)
    return w, h, pixels


def write_png(path, pixels):
    """Write rows of RGBA tuples as an 8-bit RGBA PNG (same format as the sheets in Img/)."""
    h, w = len(pixels), len(pixels[0])
    raw = bytearray()
    for row in pixels:
        raw.append(0)
        for px in row:
            raw.extend(px if px[3] else TRANSPARENT)

    def chunk(t, body):
        return (struct.pack(">I", len(body)) + t + body
                + struct.pack(">I", zlib.crc32(t + body) & 0xFFFFFFFF))

    with open(path, "wb") as fh:
        fh.write(PNG_SIG)
        fh.write(chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)))
        fh.write(chunk(b"IDAT", zlib.compress(bytes(raw), 9)))
        fh.write(chunk(b"IEND", b""))


# ---------------------------------------------------------------- helpers

def parse_wh(s):
    try:
        a, b = s.lower().split("x")
        return int(a), int(b)
    except ValueError:
        sys.exit(f"bad size '{s}', expected WxH like 8x8")


def parse_xy(s):
    try:
        a, b = s.split(",")
        return int(a), int(b)
    except ValueError:
        sys.exit(f"bad position '{s}', expected X,Y like 3,1")


def hexc(px):
    if px[3] == 0:
        return "transparent"
    if px[3] == 255:
        return "#%02x%02x%02x" % px[:3]
    return "#%02x%02x%02x%02x" % px


def parse_color(s):
    s = s.strip().lower()
    if s in ("transparent", "clear", "none"):
        return TRANSPARENT
    s = s.lstrip("#")
    if len(s) not in (6, 8):
        raise ValueError(f"bad colour '{s}'")
    v = tuple(int(s[i:i + 2], 16) for i in range(0, len(s), 2))
    return v if len(v) == 4 else v + (255,)


def crop(pixels, x0, y0, w, h):
    return [row[x0:x0 + w] for row in pixels[y0:y0 + h]]


def is_empty(block):
    return all(px[3] == 0 for row in block for px in row)


SYMBOLS = (".abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ"
           "0123456789@$%&*+=?!~^<>/\\|-_:;'\"`()[]{}")


# ---------------------------------------------------------------- spec I/O

def parse_spec_text(text, name="spec"):
    palette, frames, mode, cur = {}, [], None, None
    for ln, raw in enumerate(text.splitlines(), 1):
        line = raw.rstrip("\r\n")
        stripped = line.strip()
        if mode != "frame" and (not stripped or stripped.startswith("#")):
            continue
        if stripped.startswith("palette:"):
            mode = "palette"
            continue
        if stripped.startswith("frame:"):
            mode = "frame"
            cur = {"name": stripped[6:].split("#")[0].strip(), "rows": []}
            frames.append(cur)
            continue
        if mode == "palette":
            if "=" not in stripped:
                sys.exit(f"{name}:{ln}: palette line needs 'c = #rrggbb'")
            k, v = stripped.split("=", 1)
            k = k.strip()
            if len(k) != 1:
                sys.exit(f"{name}:{ln}: palette key must be one character, got '{k}'")
            try:
                palette[k] = parse_color(v.split()[0])  # anything after the colour is a comment
            except (ValueError, IndexError):
                sys.exit(f"{name}:{ln}: bad colour '{v.strip()}'")
        elif mode == "frame":
            if not stripped:
                continue  # blank lines inside frames are ignored
            if stripped.startswith("#") and len(stripped) > 1 and stripped[1] == " ":
                continue  # "# comment" inside frame
            cur["rows"].append(stripped)
        else:
            sys.exit(f"{name}:{ln}: content before 'palette:' or 'frame:'")
    return palette, frames


def load_spec(path, palette_file=None):
    pal = {}
    if palette_file:
        p2, _ = parse_spec_text(open(palette_file, encoding="utf-8").read(), palette_file)
        pal.update(p2)
    p, frames = parse_spec_text(open(path, encoding="utf-8").read(), path)
    pal.update(p)
    pal.setdefault(".", TRANSPARENT)
    return pal, frames


def validate(pal, frames, name):
    errors = []
    if not frames:
        errors.append("no frames")
    size = None
    for i, fr in enumerate(frames):
        rows = fr["rows"]
        if not rows:
            errors.append(f"frame {i} is empty")
            continue
        widths = {len(r) for r in rows}
        if len(widths) != 1:
            errors.append(f"frame {i}: rows have different widths {sorted(widths)}")
        s = (max(widths), len(rows))
        if size is None:
            size = s
        elif s != size:
            errors.append(f"frame {i}: size {s[0]}x{s[1]} differs from frame 0 {size[0]}x{size[1]}")
        unknown = {c for r in rows for c in r if c not in pal}
        if unknown:
            errors.append(f"frame {i}: characters not in palette: {''.join(sorted(unknown))}")
    if errors:
        sys.exit(f"{name}: " + "; ".join(errors))
    return size


def frames_to_pixels(pal, frames):
    fw, fh = len(frames[0]["rows"][0]), len(frames[0]["rows"])
    out = [[TRANSPARENT] * (fw * len(frames)) for _ in range(fh)]
    for i, fr in enumerate(frames):
        for y, row in enumerate(fr["rows"]):
            for x, c in enumerate(row):
                out[y][i * fw + x] = pal[c]
    return out


def pixels_to_spec(blocks, names=None, fixed_palette=None):
    colours = []
    if fixed_palette:
        lookup = {v: k for k, v in fixed_palette.items()}
    else:
        lookup = {TRANSPARENT: "."}
    for block in blocks:
        for row in block:
            for px in row:
                px = px if px[3] else TRANSPARENT
                if px not in lookup:
                    if fixed_palette:
                        sys.exit(f"colour {hexc(px)} not in the given palette")
                    if len(lookup) >= len(SYMBOLS):
                        sys.exit("too many colours for text format")
                    lookup[px] = SYMBOLS[len(lookup)]
                if px not in colours:
                    colours.append(px)
    lines = ["palette:"]
    for px in sorted(colours, key=lambda p: lookup[p] != "."):
        lines.append(f"  {lookup[px]} = {hexc(px)}")
    for i, block in enumerate(blocks):
        lines.append(f"frame: {names[i] if names else ''}".rstrip())
        for row in block:
            lines.append("".join(lookup[px if px[3] else TRANSPARENT] for px in row))
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------- commands

def cmd_info(a):
    w, h, px = read_png(a.png)
    counts = {}
    for row in px:
        for p in row:
            p = p if p[3] else TRANSPARENT
            counts[p] = counts.get(p, 0) + 1
    print(f"{a.png}: {w}x{h}, {len(counts)} colours (incl. transparent)")
    for p, n in sorted(counts.items(), key=lambda kv: -kv[1]):
        print(f"  {hexc(p):12} {n}")
    if a.cell:
        cw, ch = parse_wh(a.cell)
        cols, rows = w // cw, h // ch
        print(f"\ncells {cw}x{ch}: {cols} cols x {rows} rows  (# = used, . = empty)")
        print("    " + "".join(str(c % 10) for c in range(cols)))
        used = 0
        for cy in range(rows):
            line = ""
            for cx in range(cols):
                e = is_empty(crop(px, cx * cw, cy * ch, cw, ch))
                line += "." if e else "#"
                used += not e
            print(f"{cy:3} {line}")
        print(f"{used}/{cols * rows} cells used, {cols * rows - used} free")
        if w % cw or h % ch:
            print(f"WARNING: {w}x{h} is not a multiple of the cell size")


def cmd_preview(a):
    w, h, px = read_png(a.png)
    s = a.scale
    cw, ch = parse_wh(a.cell) if a.cell else (0, 0)
    bg1, bg2 = (48, 48, 56, 255), (64, 64, 72, 255)
    grid = (255, 0, 255, 255)
    out = []
    for Y in range(h * s):
        y = Y // s
        row = []
        for X in range(w * s):
            x = X // s
            p = px[y][x]
            if cw and ((X % (cw * s) == 0) or (Y % (ch * s) == 0)):
                row.append(grid)
                continue
            if p[3] == 255:
                row.append(p)
            else:
                b = bg1 if ((X // (s * 2 if s > 2 else 4)) + (Y // (s * 2 if s > 2 else 4))) % 2 else bg2
                al = p[3] / 255
                row.append(tuple(int(p[i] * al + b[i] * (1 - al)) for i in range(3)) + (255,))
        out.append(row)
    write_png(a.out, out)
    print(f"wrote {a.out} ({w * s}x{h * s})")


def cmd_extract(a):
    w, h, px = read_png(a.png)
    cw, ch = parse_wh(a.cell)
    x0, y0 = parse_xy(a.at)
    blocks, names = [], []
    for i in range(a.count):
        cx = x0 + i
        if (cx + 1) * cw > w or (y0 + 1) * ch > h:
            sys.exit(f"cell {cx},{y0} is outside the {w}x{h} sheet")
        blocks.append(crop(px, cx * cw, y0 * ch, cw, ch))
        names.append(f"cell {cx},{y0}")
    fixed = None
    if a.palette:
        fixed, _ = parse_spec_text(open(a.palette, encoding="utf-8").read(), a.palette)
        fixed.setdefault(".", TRANSPARENT)
    text = f"# extracted from {a.png} cell {x0},{y0} ({cw}x{ch})\n" + pixels_to_spec(blocks, names, fixed)
    if a.out:
        open(a.out, "w", encoding="utf-8").write(text)
        print(f"wrote {a.out}")
    else:
        sys.stdout.write(text)


def cmd_render(a):
    pal, frames = load_spec(a.spec, a.palette)
    fw, fh = validate(pal, frames, a.spec)
    write_png(a.out, frames_to_pixels(pal, frames))
    print(f"wrote {a.out} ({len(frames)} frame(s) of {fw}x{fh})")


def cmd_place(a):
    w, h, sheet = read_png(a.sheet)
    sw, sh, spr = read_png(a.sprite)
    cw, ch = parse_wh(a.cell)
    x0, y0 = parse_xy(a.at)
    if sh != ch or sw % cw:
        sys.exit(f"sprite is {sw}x{sh}; must be {ch}px tall and a multiple of {cw}px wide")
    n = sw // cw
    if (x0 + n) * cw > w or (y0 + 1) * ch > h:
        sys.exit(f"{n} cell(s) at {x0},{y0} do not fit in the {w}x{h} sheet "
                 f"({w // cw}x{h // ch} cells)")
    for i in range(n):
        if not is_empty(crop(sheet, (x0 + i) * cw, y0 * ch, cw, ch)) and not a.force:
            sys.exit(f"cell {x0 + i},{y0} is not empty; use --force to overwrite")
    for y in range(ch):
        for x in range(sw):
            sheet[y0 * ch + y][x0 * cw + x] = spr[y][x]
    write_png(a.out, sheet)
    print(f"placed {n} cell(s) at {x0},{y0} -> {a.out}")


def cmd_palette(a):
    seen = []
    for f in a.pngs:
        _, _, px = read_png(f)
        for row in px:
            for p in row:
                if p[3] and p not in seen:
                    seen.append(p)
    seen.sort(key=lambda p: (sum(p[:3]), p))
    lines = [f"# palette from: {', '.join(a.pngs)}", "palette:", "  . = transparent"]
    syms = [s for s in SYMBOLS if s != "."]
    if len(seen) > len(syms):
        sys.exit(f"{len(seen)} colours: too many for one palette block")
    for s, p in zip(syms, seen):
        lines.append(f"  {s} = {hexc(p)}")
    text = "\n".join(lines) + "\n"
    if a.out:
        open(a.out, "w", encoding="utf-8").write(text)
        print(f"wrote {a.out} ({len(seen)} colours)")
    else:
        sys.stdout.write(text)


def cmd_check(a):
    pal, frames = load_spec(a.spec, a.palette)
    fw, fh = validate(pal, frames, a.spec)
    used = {c for fr in frames for r in fr["rows"] for c in r}
    print(f"{a.spec}: OK, {len(frames)} frame(s) {fw}x{fh}, {len(used - {'.'})} colours used")
    unused = set(pal) - used - {"."}
    if unused and not a.palette:
        print(f"  unused palette entries: {''.join(sorted(unused))}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)

    p = sub.add_parser("info"); p.add_argument("png"); p.add_argument("--cell")
    p.set_defaults(fn=cmd_info)

    p = sub.add_parser("preview"); p.add_argument("png"); p.add_argument("-o", "--out", required=True)
    p.add_argument("--scale", type=int, default=4); p.add_argument("--cell")
    p.set_defaults(fn=cmd_preview)

    p = sub.add_parser("extract"); p.add_argument("png"); p.add_argument("--cell", required=True)
    p.add_argument("--at", required=True, help="cell X,Y (0-based, like DrawSprite)")
    p.add_argument("--count", type=int, default=1, help="consecutive cells to the right")
    p.add_argument("--palette"); p.add_argument("-o", "--out")
    p.set_defaults(fn=cmd_extract)

    p = sub.add_parser("render"); p.add_argument("spec"); p.add_argument("-o", "--out", required=True)
    p.add_argument("--palette")
    p.set_defaults(fn=cmd_render)

    p = sub.add_parser("place"); p.add_argument("sheet"); p.add_argument("sprite")
    p.add_argument("--cell", required=True); p.add_argument("--at", required=True)
    p.add_argument("-o", "--out", required=True); p.add_argument("--force", action="store_true")
    p.set_defaults(fn=cmd_place)

    p = sub.add_parser("palette"); p.add_argument("pngs", nargs="+"); p.add_argument("-o", "--out")
    p.set_defaults(fn=cmd_palette)

    p = sub.add_parser("check"); p.add_argument("spec"); p.add_argument("--palette")
    p.set_defaults(fn=cmd_check)

    a = ap.parse_args()
    a.fn(a)


if __name__ == "__main__":
    main()
