#!/usr/bin/env python3
"""Sea Dragon build script.

    python build.py              build build/SeaDragon.trd, SeaDragon.tap, SeaDragon_GS.tap
    python build.py --clean      remove the build directory

The byte-exact rebuild of the 2010 release lives at the git tag `release-2010`
(python build.py --verify there).

Requirements: Python 3.8+, sjasmplus 1.20+ (https://github.com/z00m128/sjasmplus)
and the ZX0 packer (`zx0` in PATH or tools/bin/zx0.exe, https://github.com/einar-saukas/ZX0;
on Linux/macOS the bundled .exe is run via wine unless a native zx0 is in PATH).
Tool locations can be overridden with the SJASMPLUS and ZX0 environment variables.
"""
import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(ROOT, 'tools'))

import gfx       # noqa: E402
import trd       # noqa: E402
import tzx       # noqa: E402
import zxbasic   # noqa: E402

BUILD = os.path.join(ROOT, 'build')
GEN = os.path.join(BUILD, 'gen')      # generated include files (packed screens)
BIN = os.path.join(BUILD, 'bin')      # sjasmplus output
GS = os.path.join(BUILD, 'gs')        # General Sound data parts
PACKED = os.path.join(BUILD, 'packed')  # ZX0-packed game blocks for the loaders

# game blocks packed for the loaders: (file in build/bin or a repo path, symbol prefix)
PACKED_BLOCKS = [('bin:sd_main.C', 'MAIN'), ('bin:sd_p3.C', 'P3'), ('bin:sd_p1.C', 'P1'),
                 ('bin:sd_p4.C', 'P4'), ('bin:sd_p6.C', 'P6'), ('assets/screens/Loading.scr', 'SCREEN')]

GS_PART_SIZE = 16000                  # unpacked at #6700, packed copy at the top of memory (>= #C000)
GS_PACKED_MAX = 0x10000 - 0xC000      # packed part (with its length prefix) must stay above the loader
TRD_BASIC_SECTORS = 255               # SEADRAG.B covers the first 255 sectors of the monoblock
SCREENS = ['FlagUSA.scr', 'FlagUSSR.scr']


def rel(path):
    return os.path.relpath(path, ROOT).replace('\\', '/')


def find_tool(env, names, fallbacks=()):
    if os.environ.get(env):
        return [os.environ[env]]
    for n in names:
        p = shutil.which(n)
        if p:
            return [p]
    for f in fallbacks:
        if os.path.exists(f):
            if os.name != 'nt' and f.lower().endswith('.exe'):
                if shutil.which('wine'):
                    return ['wine', f]
                continue
            return [f]
    sys.exit('error: %s not found (set the %s environment variable)' % (names[0], env))


def run(cmd, **kw):
    r = subprocess.run(cmd, cwd=kw.pop('cwd', ROOT), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, **kw)
    out = r.stdout.decode('utf-8', 'replace')
    if r.returncode:
        sys.stdout.write(out)
        sys.exit('error: command failed: %s' % ' '.join(cmd))
    return out


class Packer:
    """ZX0 compressor (runs in the cache directory)."""

    def __init__(self):
        self.kind = 'zx0'
        self.tool = find_tool('ZX0', ['zx0'], [os.path.join(ROOT, 'tools', 'bin', 'zx0.exe')])

    def pack(self, src, dst):
        """Pack with a cache in build/cache keyed by packer + input (ZX0 is slow on big samples).

        Returns ZX0's "delta": how far the end of the packed data must lie past the
        end of the unpacked data to unpack in place (forward)."""
        data = open(src, 'rb').read()
        key = hashlib.sha1(self.kind.encode() + b':' + data).hexdigest()
        cached = os.path.join(BUILD, 'cache', key)
        if not os.path.exists(cached) or not os.path.exists(cached + '.delta'):
            os.makedirs(os.path.dirname(cached), exist_ok=True)
            tmp = cached + '.tmp'
            work = tmp + '.in'
            shutil.copyfile(src, work)
            if os.path.exists(tmp):
                os.remove(tmp)
            out = run(self.tool + ['-f', os.path.basename(work), os.path.basename(tmp)], cwd=os.path.dirname(tmp))
            os.remove(work)
            m = re.search(r'delta (\d+)', out)
            open(cached + '.delta', 'w').write(m.group(1) if m else '0')
            os.replace(tmp, cached)
        shutil.copyfile(cached, dst)
        return int(open(cached + '.delta').read())

    def pack_with_length(self, src, dst):
        """Packed data for the GS loader: a 2-byte length prefix, then the ZX0 stream."""
        self.pack(src, dst)
        data = open(dst, 'rb').read()
        open(dst, 'wb').write(len(data).to_bytes(2, 'little') + data)


def delta_encode(data):
    """Byte delta encoding used for GS samples (decoded by DeltaDecode in the GS loader)."""
    out = bytearray(len(data))
    prev = 0
    for i, b in enumerate(data):
        out[i] = (b - prev) & 0xFF
        prev = b
    return bytes(out)


def gs_sources():
    d = os.path.join(ROOT, 'assets', 'gs')
    return sorted(f for f in os.listdir(d) if f.endswith(('.mod', '.raw')))


def pack_gs(packer):
    """assets/gs/xNN.(mod|raw) -> build/gs/sdxNN_<part>.C : split, delta-encode, ZX0.

    Returns [(source name, [(part name, packed size), ...])]: modules first, then
    samples, in the order of the GS uploader tables."""
    os.makedirs(GS, exist_ok=True)
    sounds = []
    for name in sorted(gs_sources(), key=lambda n: (not n.endswith('.mod'), n)):
        data = open(os.path.join(ROOT, 'assets', 'gs', name), 'rb').read()
        base = 'sd' + os.path.splitext(name)[0]
        parts = []
        for k in range((len(data) + GS_PART_SIZE - 1) // GS_PART_SIZE):
            part = '%s_%d' % (base, k)
            raw = os.path.join(GS, part + '.dta')
            open(raw, 'wb').write(delta_encode(data[k * GS_PART_SIZE:(k + 1) * GS_PART_SIZE]))
            dst = os.path.join(GS, part + '.C')
            packer.pack_with_length(raw, dst)
            os.remove(raw)
            size = os.path.getsize(dst)
            if size > GS_PACKED_MAX:
                sys.exit('error: %s packs to %d bytes, more than %d' % (part, size, GS_PACKED_MAX))
            parts.append((part, size))
        sounds.append((name, parts))
    return sounds


def write_gs_plan(sounds, avoid=()):
    """build/gen/GsPlan.asm, the upload plan used by the loaders: per sound its type
    and number of parts, per part its size and sector offset in the TR-DOS monoblock
    (from OFS_GSDATA; the sectors in `avoid` are skipped).
    Returns ([(part name, offset)], whether the file changed)."""
    plan = ['; generated by build.py from assets/gs - do not edit', 'GsPlan']
    placed = []
    offset = 0
    for name, parts in sounds:
        plan.append('\tdb %d, %d\t\t; %s' % (0 if name.endswith('.mod') else 1, len(parts), name))
        for part, size in parts:
            n = (size + 255) // 256
            while any(offset <= a < offset + n for a in avoid):
                offset += 1
            plan.append('\tdw %d, OFS_GSDATA + %d\t; %s' % (size, offset, part))
            placed.append((part, offset))
            offset += n
    plan.append('\tdb #FF')
    os.makedirs(GEN, exist_ok=True)
    path = os.path.join(GEN, 'GsPlan.asm')
    text = '\n'.join(plan) + '\n'
    changed = not os.path.exists(path) or open(path, encoding='utf-8').read() != text
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    return placed, changed


def autostart_sectors(syms):
    """Data sectors (from the start of the monoblock data) that hold the autostart mark:
    TR-DOS LIST looks for #80 #AA <line> in the last two sectors of SEADRAG.B."""
    first = TRD_BASIC_SECTORS - 2 - 1 - syms['LOADER_TRDOS_SECTORS']
    return first, first + 1




def pack_screens(packer):
    os.makedirs(GEN, exist_ok=True)
    for s in SCREENS:
        packer.pack(os.path.join(ROOT, 'assets', 'screens', s), os.path.join(GEN, s + '.packed'))


def convert_assets():
    """assets/{sprites,tiles,fonts,landscape} sources (PNG/JSON/txt) -> binaries in build/gen (tools/gfx.py)."""
    try:
        gfx.convert_all(os.path.join(ROOT, 'assets'), GEN)
    except gfx.GfxError as e:
        sys.exit('error: %s' % e)


def assemble(sjasm, lang, defines):
    os.makedirs(BIN, exist_ok=True)
    cmd = sjasm + ['--nologo', '--msg=war', '--fullpath',
                   '--inc=' + rel(os.path.join(ROOT, 'src')),
                   '--inc=' + rel(os.path.join(ROOT, 'src', 'lang', lang)),
                   '--inc=' + rel(os.path.join(ROOT, 'assets')),
                   '--inc=' + rel(GEN),
                   '--outprefix=' + rel(BIN) + '/',
                   '--lst=' + rel(os.path.join(BUILD, 'SeaDragon.lst')),
                   '--sym=' + rel(os.path.join(BUILD, 'SeaDragon.sym'))]
    cmd += ['-D' + d for d in defines]
    cmd += ['src/SeaDragon.asm']
    out = run(cmd)
    log = os.path.join(BUILD, 'sjasmplus.log')
    open(log, 'w', encoding='utf-8').write(out)
    warnings = [line for line in out.splitlines() if 'warning' in line or 'error' in line]
    for w in warnings:
        print('  ' + w)


def write_packed_info(info):
    """build/gen/Packed.asm: sizes of the packed blocks (and the in-place delta of the main block)."""
    os.makedirs(GEN, exist_ok=True)
    lines = ['; generated by build.py - do not edit']
    for name, (size, delta) in info.items():
        lines.append('PACKED_%s_SIZE\tEQU %d' % (name, size))
        lines.append('PACKED_%s_DELTA\tEQU %d' % (name, delta))
    path = os.path.join(GEN, 'Packed.asm')
    text = '\n'.join(lines) + '\n'
    changed = not os.path.exists(path) or open(path, encoding='utf-8').read() != text
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    return changed


def pack_blocks(packer):
    """ZX0-pack the game blocks into build/packed; returns {name: (size, delta)}."""
    os.makedirs(PACKED, exist_ok=True)
    info = {}
    for src, name in PACKED_BLOCKS:
        dst = os.path.join(PACKED, os.path.basename(src.split(':')[-1]))
        delta = packer.pack(source_path(src), dst)
        info[name] = (os.path.getsize(dst), delta)
    return info


def read_symbols():
    syms = {}
    for line in open(os.path.join(BUILD, 'SeaDragon.sym'), encoding='utf-8', errors='replace'):
        if ': EQU ' in line:
            name, value = line.split(': EQU ')
            syms[name.strip()] = int(value.strip(), 16)
    return syms


def expand(text, syms):
    """Replace {SYMBOL} / {SYMBOL+n} / {SYMBOL-n} with decimal values from the symbol table."""
    def rep(m):
        if m.group(1) not in syms:
            sys.exit('error: unknown symbol {%s}' % m.group(1))
        return str(syms[m.group(1)] + int(m.group(2) or 0))
    return re.sub(r'\{(\w+)([+-]\d+)?\}', rep, text)


def read_layout(path, syms):
    for line in open(path, encoding='utf-8'):
        fields = expand(line.split('#', 1)[0], syms).split()
        if fields:
            yield fields


def source_path(src):
    if src.startswith('bin:'):
        return os.path.join(BIN, src[4:])
    if src.startswith('pack:'):
        return os.path.join(PACKED, src[5:])
    if src.startswith('gs:'):
        return os.path.join(GS, src[3:])
    return os.path.join(ROOT, src)


def read_file(src):
    return open(source_path(src), 'rb').read()


def read_basic(src, syms):
    """A .bas file with {SYMBOL} values and {BIN:file} (a file from build/bin as raw bytes)."""
    text = open(source_path(src), encoding='utf-8').read()
    text = re.sub(r'\{BIN:([^}]+)\}',
                  lambda m: ''.join('\\x%02X' % b for b in read_file('bin:' + m.group(1))), text)
    return zxbasic.parse(expand(text, syms))


def pack_trd(gs_parts, syms, truncate):
    """TR-DOS monoblock described by platform/trdos/disk.txt.

    SEADRAG.B (BASIC with the boot stub in a REM line) is followed, sector by
    sector, by the loader and then by the data at the offsets the assembler
    computed (src/loader/DiskLayout.asm). Since a catalogue entry can only cover
    255 sectors, the tail after the BASIC part is described by extra entries
    SEADRAG.0, SEADRAG.1, ... lying right after it."""
    basic = None
    loader = None
    data = bytearray()
    placed = []

    def place(offset, blob, what):
        start = offset * 256
        if len(data) < start:
            data.extend(bytes(start - len(data)))
        if len(data) > start:
            sys.exit('error: %s overlaps the previous file in the monoblock' % what)
        data.extend(blob)
        data.extend(bytes(-len(data) % 256))
        placed.append(what)

    for fields in read_layout(os.path.join(ROOT, 'platform', 'trdos', 'disk.txt'), syms):
        key, src = fields[0], fields[-1]
        if key == 'BASIC':
            basic, variables, autostart = read_basic(src, syms)
            if variables:
                sys.exit('error: %s: variables are not supported on disk' % src)
        elif key == 'LOADER':
            loader = read_file(src)
            if (len(loader) + 255) // 256 != syms['LOADER_TRDOS_SECTORS']:
                sys.exit('error: loader size does not match LOADER_TRDOS_SECTORS')
        elif key == '@gs':
            for part, offset in gs_parts:
                place(syms['OFS_GSDATA'] + offset, read_file('gs:' + part + '.C'), part)
        else:
            place(int(key), read_file(src), src)
    loader += bytes(-len(loader) % 256)
    # BASIC file as TR-DOS saves it with LINE: the program, then #80 #AA and the
    # autostart line (catalogue: start = length = program length).
    mark = bytes([0x80, 0xAA, autostart & 0xFF, autostart >> 8]) if autostart is not None else b''
    program = basic + mark
    if len(program) > 256:
        sys.exit('error: the BASIC part must fit one sector')
    program += bytes(-len(program) % 256)
    # SEADRAG.B spans TRD_BASIC_SECTORS sectors: TR-DOS loads only the BASIC part (its
    # length field) and #5CF4 then points right after it; the rest of the monoblock
    # goes on in SEADRAG.0, .1, ... TR-DOS LIST looks for the autostart mark in the
    # last two sectors of the file: they are kept free of data (write_gs_plan) and
    # get the mark too.
    block = bytearray(program + loader + bytes(data))
    first = TRD_BASIC_SECTORS * 256
    if mark:
        at = (TRD_BASIC_SECTORS - 2) * 256
        if len(block) < first:
            block.extend(bytes(first - len(block)))
        if any(block[at:first]):
            sys.exit('error: the autostart sectors of SEADRAG.B are not free')
        block[at:at + len(mark)] = mark
    block = bytes(block)
    files = [trd.TrdFile('SEADRAG', 'B', block[:first], len(basic), length=len(basic))]
    tail = block[first:]
    for i in range(0, len(tail), first):
        files.append(trd.TrdFile('SEADRAG', str(i // first), tail[i:i + first], 0))
    out = os.path.join(BUILD, 'SeaDragon.trd')
    open(out, 'wb').write(trd.build(files, truncate=truncate))
    return out


def add_chunks(tape, data, syms):
    """Headerless blocks of TAPE_CHUNK bytes, as read by the tape loader."""
    size = syms['TAPE_CHUNK']
    for k in range(0, len(data), size):
        tape.add_data(data[k:k + size])


def pack_tape(gs_parts, syms, with_gs):
    """Tape image (.tap) described by platform/tape/tape.txt; lines marked `gs` / `nogs`
    go only to the tape with / without the General Sound data."""
    tape = tzx.Tape()
    for fields in read_layout(os.path.join(ROOT, 'platform', 'tape', 'tape.txt'), syms):
        only = fields[4] if len(fields) > 4 else None
        if (only == 'gs' and not with_gs) or (only == 'nogs' and with_gs):
            continue
        ftype, name, start, src = fields[:4]
        if src == '@gs':
            for part, offset in gs_parts:
                add_chunks(tape, read_file('gs:' + part + '.C'), syms)
        elif ftype == 'B':
            prog, variables, autostart = read_basic(src, syms)
            tape.add(tzx.program(name, prog, variables, autostart), 0)
        elif ftype == 'C':
            tape.add(tzx.code(name, read_file(src), int(start)), 0)
        else:
            add_chunks(tape, read_file(src), syms)
    out = os.path.join(BUILD, 'SeaDragon_GS.tap' if with_gs else 'SeaDragon.tap')
    open(out, 'wb').write(tape.tap())
    return out


def main():
    ap = argparse.ArgumentParser(description='Build Sea Dragon')
    ap.add_argument('--clean', action='store_true', help='remove the build directory and exit')
    ap.add_argument('--lang', default='en', help='text language (directory in src/lang)')
    ap.add_argument('--full-disk', action='store_true', help='write a full 640K image instead of a truncated one')
    ap.add_argument('-D', dest='defines', action='append', default=[], help='extra sjasmplus define')
    args = ap.parse_args()

    if args.clean:
        shutil.rmtree(BUILD, ignore_errors=True)
        return
    sjasm = find_tool('SJASMPLUS', ['sjasmplus'], [r'C:\sjasmplus\sjasmplus.exe'])
    packer = Packer()
    defines = list(args.defines)

    os.makedirs(BUILD, exist_ok=True)
    print('* packing screens')
    pack_screens(packer)
    print('* packing General Sound data')
    sounds = pack_gs(packer)
    print('* converting graphics assets')
    convert_assets()
    # The loaders need the packed sizes of the game blocks, which exist only after
    # assembling: assemble, pack, and assemble again if the sizes changed (the game
    # binaries themselves do not depend on them).
    if not os.path.exists(os.path.join(GEN, 'Packed.asm')):
        write_packed_info({name: (1, 0) for src, name in PACKED_BLOCKS})
    parts, _ = write_gs_plan(sounds)
    for attempt in range(4):
        print('* assembling')
        assemble(sjasm, args.lang, defines)
        print('* packing game blocks')
        changed = write_packed_info(pack_blocks(packer))
        syms = read_symbols()
        mark = autostart_sectors(syms)
        if mark[0] < syms['OFS_GSDATA']:
            sys.exit('error: the autostart sectors of SEADRAG.B fall before the GS data')
        parts, plan_changed = write_gs_plan(sounds, [m - syms['OFS_GSDATA'] for m in mark])
        if not changed and not plan_changed:
            break
    else:
        sys.exit('error: packed sizes do not settle')
    syms = read_symbols()
    print('* writing TR-DOS image')
    print('  ' + rel(pack_trd(parts, syms, truncate=not args.full_disk)))
    print('* writing tape images')
    print('  ' + rel(pack_tape(parts, syms, with_gs=False)))
    print('  ' + rel(pack_tape(parts, syms, with_gs=True)))


if __name__ == '__main__':
    main()
