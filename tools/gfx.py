#!/usr/bin/env python3
"""Sea Dragon graphics converter: binary game data <-> editable PNG / text sources.

    python tools/gfx.py export [sprites|tiles|font|landscape|all] [--from build/gen] [--to assets]
    python tools/gfx.py import [sprites|tiles|font|landscape|all] [--from assets]    [--to build/gen]
    python tools/gfx.py check                 round-trip every asset
    python tools/gfx.py render-map [out.png]  preview of the whole level

The build runs `import all` (see build.py: convert_assets). `export` is the reverse
and is only needed to bootstrap the sources from binaries or after format changes.
All PNGs are 1 image pixel = 1 Spectrum pixel (no upscaling). See assets/README.md.

No third-party packages are needed: PNG is read/written by a small built-in codec
(Pillow is used only as a fallback to read exotic PNG variants such as interlaced).
"""
import argparse
import json
import os
import re
import struct
import sys
import tempfile
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS = os.path.join(ROOT, 'assets')
GEN = os.path.join(ROOT, 'build', 'gen')

KINDS = ('sprites', 'tiles', 'font', 'landscape')


class GfxError(Exception):
    pass


# ---------------------------------------------------------------- PNG codec

def write_png(path, rows, palette, transparent0=False):
    """Write rows of palette indices as an 8-bit indexed PNG (deterministic output)."""
    h, w = len(rows), len(rows[0])
    raw = b''.join(b'\0' + bytes(r) for r in rows)

    def chunk(tag, data):
        c = struct.pack('>I', len(data)) + tag + data
        return c + struct.pack('>I', zlib.crc32(tag + data) & 0xFFFFFFFF)

    out = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 3, 0, 0, 0))
    out += chunk(b'PLTE', bytes(c for rgb in palette for c in rgb))
    if transparent0:
        out += chunk(b'tRNS', b'\0')
    out += chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b'')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(out)


def read_png(path):
    """Return rows of (r, g, b, a) tuples. Handles all non-interlaced PNG variants."""
    data = open(path, 'rb').read()
    if data[:8] != b'\x89PNG\r\n\x1a\n':
        raise GfxError('%s: not a PNG file' % path)
    pos, idat, plte, trns, hdr = 8, b'', None, None, None
    while pos < len(data):
        n, tag = struct.unpack('>I4s', data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        pos += 12 + n
        if tag == b'IHDR':
            hdr = struct.unpack('>IIBBBBB', body)
        elif tag == b'PLTE':
            plte = body
        elif tag == b'tRNS':
            trns = body
        elif tag == b'IDAT':
            idat += body
    w, h, depth, ctype, _, _, interlace = hdr
    if interlace or depth == 16:
        return _read_png_pillow(path)
    chans = {0: 1, 2: 3, 3: 1, 4: 2, 6: 4}[ctype]
    bpp = max(1, chans * depth // 8)
    stride = (w * chans * depth + 7) // 8
    raw = zlib.decompress(idat)
    rows, prev = [], bytearray(stride)
    for y in range(h):
        ft = raw[y * (stride + 1)]
        line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c = prev[i - bpp] if i >= bpp else 0
            if ft == 1:
                line[i] = (line[i] + a) & 255
            elif ft == 2:
                line[i] = (line[i] + b) & 255
            elif ft == 3:
                line[i] = (line[i] + (a + b) // 2) & 255
            elif ft == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                pr = a if pa <= pb and pa <= pc else (b if pb <= pc else c)
                line[i] = (line[i] + pr) & 255
        prev = line
        rows.append(_png_row(line, w, depth, ctype, plte, trns))
    return rows


def _png_row(line, w, depth, ctype, plte, trns):
    if depth < 8:
        mask = (1 << depth) - 1
        vals = [(line[x * depth // 8] >> (8 - depth - (x * depth) % 8)) & mask for x in range(w)]
    else:
        vals = None
    out = []
    for x in range(w):
        if ctype == 3:
            i = vals[x] if vals else line[x]
            a = trns[i] if trns and i < len(trns) else 255
            out.append((plte[3 * i], plte[3 * i + 1], plte[3 * i + 2], a))
        elif ctype == 0:
            v = vals[x] * 255 // ((1 << depth) - 1) if vals else line[x]
            out.append((v, v, v, 255))
        elif ctype == 2:
            out.append((line[3 * x], line[3 * x + 1], line[3 * x + 2], 255))
        elif ctype == 4:
            out.append((line[2 * x],) * 3 + (line[2 * x + 1],))
        else:
            out.append(tuple(line[4 * x:4 * x + 4]))
    return out


def _read_png_pillow(path):
    try:
        from PIL import Image
    except ImportError:
        raise GfxError('%s: interlaced/16-bit PNG: re-save it as a plain 8-bit PNG '
                       'or install Pillow (pip install Pillow)' % path)
    im = Image.open(path).convert('RGBA')
    w, h = im.size
    px = list(im.getdata())
    return [px[y * w:(y + 1) * w] for y in range(h)]


def classify(rows, palette, transparent0=False):
    """Map RGBA pixels to the nearest palette index (alpha < 128 -> index 0)."""
    cache, out = {}, []
    for row in rows:
        line = []
        for px in row:
            idx = cache.get(px)
            if idx is None:
                if px[3] < 128:
                    idx = 0
                else:
                    idx = min(range(len(palette)),
                              key=lambda i: sum((palette[i][k] - px[k]) ** 2 for k in range(3))
                              + (100000 if (transparent0 and i == 0) else 0))
                cache[px] = idx
            line.append(idx)
        out.append(line)
    return out


def load_indexed(path, palette, transparent0=False):
    return classify(read_png(path), palette, transparent0)


# ---------------------------------------------------------------- sheets

def make_canvas(w, h, fill):
    return [[fill] * w for _ in range(h)]


def paste(canvas, cell, x0, y0):
    for y, row in enumerate(cell):
        canvas[y0 + y][x0:x0 + len(row)] = row


def crop(grid, x0, y0, w, h):
    return [row[x0:x0 + w] for row in grid[y0:y0 + h]]


def check_size(path, grid, w, h):
    if len(grid) != h or len(grid[0]) != w:
        raise GfxError('%s: image is %dx%d, expected %dx%d (do not resize the sheet)'
                       % (path, len(grid[0]), len(grid), w, h))


# ---------------------------------------------------------------- sprites
#
# Pixel states of a sprite cell (palette indices of the sprite PNGs):
TRANSP, PAPER, INK, INKKEEP, GAP = range(5)
SPR_PAL = [(255, 0, 255), (0, 0, 0), (255, 255, 255), (255, 255, 0), (128, 128, 128)]
# (mask bit, sprite bit) -> state.  The game does  screen = (screen AND mask) OR sprite.
STATE = {(0, 0): PAPER, (0, 1): INK, (1, 0): TRANSP, (1, 1): INKKEEP}
UNSTATE = {v: k for k, v in STATE.items()}


def shift_frame(fr, k, fill):
    """Shift a frame k pixels right; pixels shifted in get `fill`, GAP cells stay GAP."""
    out = []
    for row in fr:
        new = []
        for x, v in enumerate(row):
            if v == GAP:
                new.append(GAP)
            else:
                sx = x - k
                src = row[sx] if sx >= 0 else GAP
                new.append(src if src != GAP else fill)
        out.append(new)
    return out


class Masked:
    """Mask+sprite sprite: `cols` bytes wide, `rows` data rows, 2 bytes (mask, sprite) per cell.

    Rows are stored in zig-zag ("snake") order: even rows left to right, odd rows right to left.
    The game prints every data row on two screen lines.
    """
    fill = TRANSP

    def __init__(self, cols, rows):
        self.cols, self.rows = cols, rows
        self.w, self.h = cols * 8, rows
        self.size = cols * rows * 2

    def decode(self, d):
        fr = []
        for r in range(self.rows):
            cells = [d[(r * self.cols + i) * 2:(r * self.cols + i) * 2 + 2] for i in range(self.cols)]
            if r & 1:
                cells.reverse()
            fr.append([STATE[(m >> b & 1, s >> b & 1)] for m, s in cells for b in range(7, -1, -1)])
        return fr

    def encode(self, fr):
        out = bytearray()
        for r, row in enumerate(fr):
            cells = []
            for c in range(self.cols):
                m = s = 0
                for v in row[c * 8:c * 8 + 8]:
                    if v not in UNSTATE:
                        raise GfxError('grey (unused) pixel inside a sprite')
                    mb, sb = UNSTATE[v]
                    m, s = m << 1 | mb, s << 1 | sb
                cells.append((m, s))
            if r & 1:
                cells.reverse()
            for m, s in cells:
                out += bytes((m, s))
        return bytes(out)


class Mono:
    """1-bit XOR sprite (bubbles, missile): `cols` bytes wide, `rows` rows, snake order, one byte per cell."""
    fill = PAPER

    def __init__(self, cols, rows):
        self.cols, self.rows = cols, rows
        self.w, self.h = cols * 8, rows
        self.size = cols * rows

    def decode(self, d):
        fr = []
        for r in range(self.rows):
            cells = list(d[r * self.cols:(r + 1) * self.cols])
            if r & 1:
                cells.reverse()
            fr.append([INK if c >> b & 1 else PAPER for c in cells for b in range(7, -1, -1)])
        return fr

    def encode(self, fr):
        out = bytearray()
        for r, row in enumerate(fr):
            cells = []
            for c in range(self.cols):
                v = 0
                for px in row[c * 8:c * 8 + 8]:
                    if px not in (PAPER, INK):
                        raise GfxError('only black/white pixels are allowed in this sprite')
                    v = v << 1 | (px == INK)
                cells.append(v)
            if r & 1:
                cells.reverse()
            out += bytes(cells)
        return bytes(out)


class Submarine(Mono):
    """Player submarine: 40x11 px, 1-bit. Rows 0-4 store only the two middle bytes, rows 5-10 all five.

    The cells that are not stored are GAP (grey) in the PNG and must stay grey.
    """
    def __init__(self):
        super().__init__(5, 11)
        self.size = 40

    def cols_of(self, r):
        return (2, 3) if r < 5 else (0, 1, 2, 3, 4)

    def decode(self, d):
        fr, p = [], 0
        for r in range(self.rows):
            cols = self.cols_of(r)
            cells = list(d[p:p + len(cols)])
            p += len(cols)
            if r & 1:
                cells.reverse()
            row = [GAP] * 40
            for c, v in zip(cols, cells):
                for b in range(8):
                    row[c * 8 + b] = INK if v >> (7 - b) & 1 else PAPER
            fr.append(row)
        return fr

    def encode(self, fr):
        out = bytearray()
        for r, row in enumerate(fr):
            cells = []
            for c in range(5):
                px = row[c * 8:c * 8 + 8]
                if c in self.cols_of(r):
                    if any(v not in (PAPER, INK) for v in px):
                        raise GfxError('submarine row %d: only black/white pixels allowed' % r)
                    cells.append(sum((v == INK) << (7 - i) for i, v in enumerate(px)))
                elif any(v != GAP for v in px):
                    raise GfxError('submarine row %d byte %d is not stored in the game; keep it grey' % (r, c))
            if r & 1:
                cells.reverse()
            out += bytes(cells)
        return bytes(out)


def make_kind(spec):
    k = spec['kind']
    if k == 'masked':
        return Masked(spec['cols'], spec['rows'])
    if k == 'mono':
        return Mono(spec['cols'], spec['rows'])
    if k == 'submarine':
        return Submarine()
    raise GfxError('unknown sprite kind %r' % k)


# name -> (kind, cols, rows, variants, frames per variant, order); the original layout of each .bin
SPRITES = {}
for _n in ('Rock', 'Gun', 'Laser'):
    SPRITES[_n] = ('masked', 3, 8, 2, 8, 'variant-major')
for _n in ('CruiserL', 'CruiserR', 'Explosion', 'Launcher', 'MineF', 'MineH', 'Reactor', 'Shield'):
    SPRITES[_n] = ('masked', 3, 8, 1, 8, 'variant-major')
for _n in ('Beam', 'Board', 'Bomb', 'Bullet', 'SEmpty'):
    SPRITES[_n] = ('masked', 2, 4, 1, 8, 'variant-major')
SPRITES['Bubble'] = ('mono', 2, 5, 1, 8, 'variant-major')
SPRITES['Missile'] = ('mono', 2, 5, 1, 4, 'variant-major')
SPRITES['Submarine'] = ('submarine', 5, 11, 2, 8, 'shift-major')
del _n


def frame_index(spec, v, k):
    return v * spec['frames'] + k if spec['order'] == 'variant-major' else k * spec['variants'] + v


def sprite_sheet_size(spec, kind):
    return spec['frames'] * (kind.w + 1) - 1, spec['variants'] * (kind.h + 1) - 1


def export_sprite(name, binpath, outdir):
    kind_, cols, rows, nv, nf, order = SPRITES[name]
    spec = {'kind': kind_, 'cols': cols, 'rows': rows, 'variants': nv, 'frames': nf, 'order': order}
    kind = make_kind(spec)
    data = open(binpath, 'rb').read()
    if len(data) != kind.size * nv * nf:
        raise GfxError('%s: unexpected size %d' % (binpath, len(data)))
    frames = {}
    for v in range(nv):
        for k in range(nf):
            i = frame_index(spec, v, k)
            frames[v, k] = kind.decode(data[i * kind.size:(i + 1) * kind.size])
    # frames 1.. of a variant that are exact 1-pixel-per-step shifts of frame 0 are not stored
    spec['derived'] = [nf > 1 and all(shift_frame(frames[v, 0], k, kind.fill) == frames[v, k]
                                      for k in range(1, nf)) for v in range(nv)]
    w, h = sprite_sheet_size(spec, kind)
    canvas = make_canvas(w, h, GAP)
    for v in range(nv):
        for k in range(1 if spec['derived'][v] else nf):
            paste(canvas, frames[v, k], k * (kind.w + 1), v * (kind.h + 1))
    write_png(os.path.join(outdir, name + '.png'), canvas, SPR_PAL, transparent0=True)
    return spec


def read_sprite_sheet(png, spec):
    """Return {(variant, frame): frame pixels} for the stored cells of a sprite PNG."""
    kind = make_kind(spec)
    grid = load_indexed(png, SPR_PAL, transparent0=True)
    check_size(png, grid, *sprite_sheet_size(spec, kind))
    frames = {}
    for v in range(spec['variants']):
        for k in range(1 if spec['derived'][v] else spec['frames']):
            frames[v, k] = crop(grid, k * (kind.w + 1), v * (kind.h + 1), kind.w, kind.h)
    return spec, kind, frames


def import_sprite(name, spec, srcdir):
    png = os.path.join(srcdir, name + '.png')
    try:
        spec, kind, frames = read_sprite_sheet(png, spec)
        for v in range(spec['variants']):
            if spec['derived'][v]:
                for k in range(1, spec['frames']):
                    frames[v, k] = shift_frame(frames[v, 0], k, kind.fill)
        out = [None] * (spec['variants'] * spec['frames'])
        for (v, k), fr in frames.items():
            out[frame_index(spec, v, k)] = kind.encode(fr)
    except GfxError as e:
        raise GfxError('%s: %s' % (png, e))
    return b''.join(out)


def sprites_export(src, dst):
    manifest = {}
    for name in sorted(SPRITES):
        manifest[name] = export_sprite(name, os.path.join(src, 'sprites', name + '.bin'),
                                       os.path.join(dst, 'sprites'))
    with open(os.path.join(dst, 'sprites', 'sprites.json'), 'w', newline='\n') as f:
        f.write('{\n' + ',\n'.join('  %s: %s' % (json.dumps(n), json.dumps(m)) for n, m in manifest.items())
                + '\n}\n')


def sprites_import(src, dst):
    manifest = json.load(open(os.path.join(src, 'sprites', 'sprites.json')))
    os.makedirs(os.path.join(dst, 'sprites'), exist_ok=True)
    for name, spec in manifest.items():
        data = import_sprite(name, spec, os.path.join(src, 'sprites'))
        open(os.path.join(dst, 'sprites', name + '.bin'), 'wb').write(data)


# ---------------------------------------------------------------- tiles
#
# tiles/Tiles.bin = 16 banks of 256 bytes: banks 0-7 hold the 32 single tiles (8 bytes each: 2 znaks x 4 rows)
# pre-shifted by 0..7 pixels, banks 8-15 the 21 double tiles (12 bytes: 3 znaks x 4 rows). Inside a tile the
# bytes are znak-major: znak 0 rows 0-3, znak 1 rows 0-3, ... Each row is printed on two screen lines.
# The shifted banks are derived from bank 0: shift right k pixels, the pixels shifted in take the per-row
# "left context" bit (the red column left of every tile in the PNG), the right overflow is cut off.

TILE_PAL = [(0, 0, 0), (255, 255, 255), (110, 0, 0), (255, 130, 130), (128, 128, 128)]
TILE_SETS = {  # name: (znaks per tile, tile count, first bank, tiles per sheet row)
    'single': (2, 32, 0, 8),
    'double': (3, 21, 8, 7),
}
TILE_ROWS = 4


def tile_bits(data, w):
    return [[data[z * 4 + r] >> (7 - i) & 1 for z in range(w) for i in range(8)] for r in range(TILE_ROWS)]


def tile_bytes(bits, w):
    return bytes(sum(bits[r][z * 8 + i] << (7 - i) for i in range(8)) for z in range(w) for r in range(TILE_ROWS))


def tile_shift(base, k, ctx):
    return [[ctx[r]] * k + base[r][:len(base[r]) - k] for r in range(TILE_ROWS)]


def tile_sheet_geometry(name):
    zn, count, _, per = TILE_SETS[name]
    cw = zn * 8 + 1  # context column + tile
    nrows = -(-count // per)
    return cw, per, nrows, per * (cw + 1) - 1, nrows * (TILE_ROWS + 1) - 1


def tiles_export(src, dst):
    d = open(os.path.join(src, 'tiles', 'Tiles.bin'), 'rb').read()
    if len(d) != 4096:
        raise GfxError('Tiles.bin must be 4096 bytes')
    for name, (zn, count, bank0, per) in TILE_SETS.items():
        sz = zn * 4
        cw, per, nrows, w, h = tile_sheet_geometry(name)
        canvas = make_canvas(w, h, 4)
        for code in range(count):
            banks = [tile_bits(d[(bank0 + k) * 256 + code * sz:(bank0 + k) * 256 + (code + 1) * sz], zn)
                     for k in range(8)]
            ctx = [banks[1][r][0] for r in range(TILE_ROWS)]
            for k in range(8):
                if tile_shift(banks[0], k, ctx) != banks[k]:
                    raise GfxError('%s tile %d: bank %d is not a shifted copy of bank 0' % (name, code, k))
            cell = [[2 + ctx[r]] + [banks[0][r][x] for x in range(zn * 8)] for r in range(TILE_ROWS)]
            paste(canvas, cell, code % per * (cw + 1), code // per * (TILE_ROWS + 1))
        write_png(os.path.join(dst, 'tiles', name + '.png'), canvas, TILE_PAL)


def tiles_import(src, dst):
    out = bytearray(4096)
    for name, (zn, count, bank0, per) in TILE_SETS.items():
        sz = zn * 4
        cw, per, nrows, w, h = tile_sheet_geometry(name)
        png = os.path.join(src, 'tiles', name + '.png')
        grid = load_indexed(png, TILE_PAL)
        check_size(png, grid, w, h)
        for code in range(count):
            cell = crop(grid, code % per * (cw + 1), code // per * (TILE_ROWS + 1), cw, TILE_ROWS)
            ctx = [row[0] in (1, 3) for row in cell]
            base = [[int(v == 1 or v == 3) for v in row[1:]] for row in cell]
            ctx = [int(c) for c in ctx]
            for k in range(8):
                o = (bank0 + k) * 256 + code * sz
                out[o:o + sz] = tile_bytes(tile_shift(base, k, ctx), zn)
    os.makedirs(os.path.join(dst, 'tiles'), exist_ok=True)
    open(os.path.join(dst, 'tiles', 'Tiles.bin'), 'wb').write(bytes(out))


# ---------------------------------------------------------------- font

FONT_PAL = [(0, 0, 0), (255, 255, 255), (128, 128, 128)]
FONT_GLYPHS, FONT_COLS = 96, 16


def font_geometry():
    rows = FONT_GLYPHS // FONT_COLS
    return FONT_COLS * 9 - 1, rows * 9 - 1


def font_export(src, dst):
    d = open(os.path.join(src, 'fonts', 'main.fnt'), 'rb').read()
    if len(d) != FONT_GLYPHS * 8:
        raise GfxError('main.fnt must be 768 bytes')
    w, h = font_geometry()
    canvas = make_canvas(w, h, 2)
    for g in range(FONT_GLYPHS):
        cell = [[d[g * 8 + r] >> (7 - x) & 1 for x in range(8)] for r in range(8)]
        paste(canvas, cell, g % FONT_COLS * 9, g // FONT_COLS * 9)
    write_png(os.path.join(dst, 'fonts', 'main.png'), canvas, FONT_PAL)


def font_import(src, dst):
    png = os.path.join(src, 'fonts', 'main.png')
    grid = load_indexed(png, FONT_PAL)
    check_size(png, grid, *font_geometry())
    out = bytearray()
    for g in range(FONT_GLYPHS):
        cell = crop(grid, g % FONT_COLS * 9, g // FONT_COLS * 9, 8, 8)
        out += bytes(sum((v == 1) << (7 - x) for x, v in enumerate(row)) for row in cell)
    os.makedirs(os.path.join(dst, 'fonts'), exist_ok=True)
    open(os.path.join(dst, 'fonts', 'main.fnt'), 'wb').write(bytes(out))


# ---------------------------------------------------------------- landscape
#
# See assets/landscape/README.md. Landscape.bin = 20 u16 row offsets (relative to the end of the table) then
# 4-byte tile records [filler0, filler1, tile code, X low byte]; LandscapeAttr.bin = same with 2-byte records
# [attribute, X low byte]. X is stored as a low byte only; the rows are sorted by X, so the full X is
# recovered by counting wrap-arounds (gaps between neighbours are < 256).

LAND_ROWS = 20
LAND_HEADER = """\
# Sea Dragon level map. Source for build/gen/landscape/Landscape.bin and LandscapeAttr.bin
# (python tools/gfx.py import landscape). Format: assets/landscape/README.md
#
# tiles R: X:tile[/ff] ...   tile = sNN (single tile NN of tiles/single.png) or dNN (double, tiles/double.png)
#                            ff   = legacy filler byte in hex (ignored by the game; kept for a bit-exact build)
# attr  R: X:aa ...          aa   = ZX attribute in hex (bit 6 bright, bits 5-3 paper, bits 2-0 ink)
# R = znak row 0..19 (top to bottom), X = column in znaks (8 px) from the start of the level;
# X ascending, neighbours less than 256 apart, first X < 256.
"""


def land_split(data, rec):
    ptrs = struct.unpack('<%dH' % LAND_ROWS, data[:2 * LAND_ROWS])
    body = data[2 * LAND_ROWS:]
    ends = list(ptrs[1:]) + [len(body)]
    rows = []
    for a, b in zip(ptrs, ends):
        seg = body[a:b]
        recs, x, prev = [], 0, None
        for i in range(0, len(seg), rec):
            lo = seg[i + rec - 1]
            if prev is not None and lo < prev:
                x += 256
            prev = lo
            recs.append((x + lo, seg[i:i + rec]))
        rows.append(recs)
    return rows


def tile_name(code):
    return ('s%02d' % (code - 32)) if 32 <= code < 64 else ('d%02d' % (code - 64))


def landscape_export(src, dst):
    land = land_split(open(os.path.join(src, 'landscape', 'Landscape.bin'), 'rb').read(), 4)
    atr = land_split(open(os.path.join(src, 'landscape', 'LandscapeAttr.bin'), 'rb').read(), 2)
    lines = [LAND_HEADER]
    for r, recs in enumerate(land):
        lines.append('tiles %d: %s' % (r, ' '.join(
            '%d:%s%s' % (x, tile_name(b[2]), '/%02x' % b[1] if b[1] else '') for x, b in recs)))
    lines.append('')
    for r, recs in enumerate(atr):
        lines.append('attr %d: %s' % (r, ' '.join('%d:%02x' % (x, b[0]) for x, b in recs)))
    os.makedirs(os.path.join(dst, 'landscape'), exist_ok=True)
    with open(os.path.join(dst, 'landscape', 'Landscape.txt'), 'w', newline='\n', encoding='utf-8') as f:
        f.write('\n'.join(lines) + '\n')


TILE_RE = re.compile(r'^(\d+):([sd])(\d+)(?:/([0-9a-fA-F]{1,2}))?$')
ATTR_RE = re.compile(r'^(\d+):([0-9a-fA-F]{1,2})$')


def check_xs(where, xs):
    for i, x in enumerate(xs):
        if i == 0 and x > 255:
            raise GfxError('%s: first X must be < 256' % where)
        if i and not 0 < x - xs[i - 1] < 256:
            raise GfxError('%s: X %d after %d (must ascend, step < 256)' % (where, x, xs[i - 1]))


def parse_landscape(path):
    """Return (tile rows [(x, code, filler)], attr rows [(x, attr)])."""
    tiles, attrs = {}, {}
    for n, line in enumerate(open(path, encoding='utf-8'), 1):
        line = line.split('#', 1)[0].strip()
        if not line:
            continue
        m = re.match(r'^(tiles|attr)\s+(\d+)\s*:(.*)$', line)
        if not m:
            raise GfxError('%s:%d: cannot parse line' % (path, n))
        kind, r, rest = m.group(1), int(m.group(2)), m.group(3).split()
        where = '%s:%d (%s %d)' % (path, n, kind, r)
        items = []
        for tok in rest:
            if kind == 'tiles':
                t = TILE_RE.match(tok)
                if not t:
                    raise GfxError('%s: bad tile %r' % (where, tok))
                num = int(t.group(3))
                if t.group(2) == 's' and num > 31 or t.group(2) == 'd' and num > 20:
                    raise GfxError('%s: no such tile %r' % (where, tok))
                code = (32 if t.group(2) == 's' else 64) + num
                items.append((int(t.group(1)), code, int(t.group(4) or '0', 16)))
            else:
                t = ATTR_RE.match(tok)
                if not t:
                    raise GfxError('%s: bad attribute %r' % (where, tok))
                a = int(t.group(2), 16)
                if a > 127:
                    raise GfxError('%s: attribute %r has bit 7 set (reserved by the engine)' % (where, tok))
                items.append((int(t.group(1)), a))
        check_xs(where, [i[0] for i in items])
        (tiles if kind == 'tiles' else attrs)[r] = items
    for name, d in (('tiles', tiles), ('attr', attrs)):
        if sorted(d) != list(range(LAND_ROWS)):
            raise GfxError('%s: need exactly rows 0..%d for "%s"' % (path, LAND_ROWS - 1, name))
    return [tiles[r] for r in range(LAND_ROWS)], [attrs[r] for r in range(LAND_ROWS)]


def pack_rows(rows, rec):
    """rows of record byte strings -> row offset table + records."""
    table, body = [], bytearray()
    for recs in rows:
        table.append(len(body))
        for r in recs:
            body += r
    return struct.pack('<%dH' % LAND_ROWS, *table) + bytes(body)


def landscape_import(src, dst):
    tiles, attrs = parse_landscape(os.path.join(src, 'landscape', 'Landscape.txt'))
    land = pack_rows([[bytes((0, fill, code, x & 255)) for x, code, fill in row] for row in tiles], 4)
    atr = pack_rows([[bytes((a, x & 255)) for x, a in row] for row in attrs], 2)
    os.makedirs(os.path.join(dst, 'landscape'), exist_ok=True)
    open(os.path.join(dst, 'landscape', 'Landscape.bin'), 'wb').write(land)
    open(os.path.join(dst, 'landscape', 'LandscapeAttr.bin'), 'wb').write(atr)
    return sum(map(len, tiles)), sum(map(len, attrs))


# ---------------------------------------------------------------- map preview

ZX_COLORS = [(0, 0, 0), (0, 0, 205), (205, 0, 0), (205, 0, 205), (0, 205, 0), (0, 205, 205), (205, 205, 0),
             (205, 205, 205)]


def render_map(src, out):
    """Render the whole level (attribute colours + tile bitmaps, shift 0) to a PNG, 1 px = 1 Spectrum pixel.

    This is an approximation for reference: every data row is drawn on two lines like the game does, tiles
    are placed at their X, an attribute entry colours the cells from its X up to the next entry.
    """
    tiles, attrs = parse_landscape(os.path.join(src, 'landscape', 'Landscape.txt'))
    tmp = tempfile.mkdtemp(prefix='gfxmap')
    tiles_import(src, tmp)
    tb = open(os.path.join(tmp, 'tiles', 'Tiles.bin'), 'rb').read()
    width = max(x for row in attrs for x, _ in row) + 4
    pal = [c for c in ZX_COLORS] + [tuple(min(255, v * 255 // 205) for v in c) for c in ZX_COLORS]
    img = [[0] * (width * 8) for _ in range(LAND_ROWS * 8)]
    cell_attr = [[0] * width for _ in range(LAND_ROWS)]
    for r, row in enumerate(attrs):
        for (x, a), nxt in zip(row, [e[0] for e in row[1:]] + [width]):
            for cx in range(x, nxt):
                cell_attr[r][cx] = a
    for r in range(LAND_ROWS):
        for cx in range(width):
            a = cell_attr[r][cx]
            paper = (a >> 3 & 7) + (8 if a & 64 else 0)
            for y in range(8):
                img[r * 8 + y][cx * 8:cx * 8 + 8] = [paper] * 8
    for r, row in enumerate(tiles):
        for x, code, _ in row:
            zn, base = (2, 0) if code < 64 else (3, 8 * 256)
            n = code - (32 if code < 64 else 64)
            data = tb[base + n * zn * 4: base + (n + 1) * zn * 4]
            bits = tile_bits(data, zn)
            for z in range(zn * 8):
                cx = x + z // 8
                if cx >= width:
                    continue
                a = cell_attr[r][cx]
                bright = 8 if a & 64 else 0
                ink, paper = (a & 7) + bright, (a >> 3 & 7) + bright
                for tr in range(TILE_ROWS):
                    for dy in range(2):
                        img[r * 8 + tr * 2 + dy][x * 8 + z] = ink if bits[tr][z] else paper
    write_png(out, img, pal)


# ---------------------------------------------------------------- driver

def do_export(kind, src, dst):
    if kind == 'sprites':
        sprites_export(src, dst)
    elif kind == 'tiles':
        tiles_export(src, dst)
    elif kind == 'font':
        font_export(src, dst)
    else:
        landscape_export(src, dst)


def do_import(kind, src, dst):
    if kind == 'sprites':
        sprites_import(src, dst)
    elif kind == 'tiles':
        tiles_import(src, dst)
    elif kind == 'font':
        font_import(src, dst)
    else:
        landscape_import(src, dst)


def convert_all(src=ASSETS, dst=GEN):
    """Import every graphics source in `src` into binaries under `dst` (used by build.py)."""
    for k in KINDS:
        do_import(k, src, dst)


def sheet_files(base):
    """All editable source files under `base` as {relative path: comparable content}."""
    out = {}
    pals = {'sprites': (SPR_PAL, True), 'tiles': (TILE_PAL, False), 'fonts': (FONT_PAL, False)}
    for sub, (pal, tr) in pals.items():
        d = os.path.join(base, sub)
        for f in sorted(os.listdir(d)):
            p = os.path.join(d, f)
            if f.endswith('.png'):
                out[sub + '/' + f] = load_indexed(p, pal, tr)
            elif f.endswith('.json'):
                out[sub + '/' + f] = json.load(open(p))
    out['landscape/Landscape.txt'] = parse_landscape(os.path.join(base, 'landscape', 'Landscape.txt'))
    return out


def read_bins(base):
    out = {}
    for sub in ('sprites', 'tiles', 'fonts', 'landscape'):
        for f in sorted(os.listdir(os.path.join(base, sub))):
            if f.endswith(('.bin', '.fnt')):
                out[sub + '/' + f] = open(os.path.join(base, sub, f), 'rb').read()
    return out


def do_check():
    """Round trip: assets -> bins -> assets' -> bins' ; compare sources and bins."""
    tmp = tempfile.mkdtemp(prefix='gfxcheck')
    bins1, assets2, bins2 = [os.path.join(tmp, n) for n in ('bins1', 'assets2', 'bins2')]
    convert_all(ASSETS, bins1)
    for k in KINDS:
        do_export(k, bins1, assets2)
    convert_all(assets2, bins2)
    bad = 0
    a, b = sheet_files(ASSETS), sheet_files(assets2)
    for name in sorted(set(a) | set(b)):
        ok = a.get(name) == b.get(name)
        bad += not ok
        if not ok:
            print('MISMATCH (source pixels) ' + name)
    x, y = read_bins(bins1), read_bins(bins2)
    for name in sorted(set(x) | set(y)):
        if x.get(name) != y.get(name):
            bad += 1
            print('MISMATCH (binary) ' + name)
    print('checked %d sources, %d binaries: %s' % (len(a), len(x), 'all round-trip OK' if not bad else '%d problems' % bad))
    return not bad


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest='cmd', required=True)
    for cmd, dsrc, ddst in (('export', GEN, ASSETS), ('import', ASSETS, GEN)):
        p = sub.add_parser(cmd)
        p.add_argument('what', nargs='?', default='all', choices=KINDS + ('all',))
        p.add_argument('--from', dest='src', default=dsrc, help='default: ' + os.path.relpath(dsrc, ROOT))
        p.add_argument('--to', dest='dst', default=ddst, help='default: ' + os.path.relpath(ddst, ROOT))
    sub.add_parser('check')
    p = sub.add_parser('render-map')
    p.add_argument('out', nargs='?', default=os.path.join(ROOT, 'build', 'map.png'))
    args = ap.parse_args()
    try:
        if args.cmd == 'check':
            sys.exit(0 if do_check() else 1)
        if args.cmd == 'render-map':
            os.makedirs(os.path.dirname(os.path.abspath(args.out)), exist_ok=True)
            render_map(ASSETS, args.out)
            print(args.out)
            return
        for k in (KINDS if args.what == 'all' else (args.what,)):
            (do_export if args.cmd == 'export' else do_import)(k, args.src, args.dst)
            print('%s %s' % (args.cmd, k))
    except GfxError as e:
        sys.exit('error: %s' % e)


if __name__ == '__main__':
    main()
