#!/usr/bin/env python3
"""Sea Dragon build script.

    python build.py              build build/SeaDragon.trd, SeaDragon.tap, SeaDragon_GS.tap,
                                 SeaDragon_opus_sd.opd, SeaDragon_opus_dd.dsk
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
import opd       # noqa: E402
import mgt       # noqa: E402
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


def write_gs_plan(sounds):
    """build/gen/GsPlan.asm, the upload plan used by the loaders: per sound its type
    and number of parts, per part its size and sector offset in the TR-DOS monoblock
    (from OFS_GSDATA).
    Returns ([(part name, offset)], whether the file changed)."""
    plan = ['; generated by build.py from assets/gs - do not edit', 'GsPlan']
    placed = []
    offset = 0
    for name, parts in sounds:
        plan.append('\tdb %d, %d\t\t; %s' % (0 if name.endswith('.mod') else 1, len(parts), name))
        for part, size in parts:
            n = (size + 255) // 256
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
    return re.sub(r'\{([\w.]+)([+-]\d+)?\}', rep, text)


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
    """A .bas file with {SYMBOL} values, {BIN:file} (a file from build/bin as raw bytes
    in a line) and {BINHEX:file} (the same as hex, for !vars)."""
    text = open(source_path(src), encoding='utf-8').read()
    text = re.sub(r'\{BINHEX:([^}]+)\}', lambda m: read_file('bin:' + m.group(1)).hex(' '), text)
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
    # BASIC file as TR-DOS saves it with LINE: the program, its variables, then #80
    # (end of the variables), #AA and the autostart line. Catalogue: length = program,
    # start = program + variables.
    mark = bytes([0x80])
    if autostart is not None:
        mark += bytes([0xAA, autostart & 0xFF, autostart >> 8])
    program = basic + variables + mark
    if len(program) > 256:
        sys.exit('error: the BASIC part must fit one sector')
    program += bytes(-len(program) % 256)
    # SEADRAG.B spans TRD_BASIC_SECTORS sectors: TR-DOS loads only the BASIC part (its
    # length field) and #5CF4 then points right after it; the rest of the monoblock
    # goes on in SEADRAG.0, .1, ... (LOAD autostarts it; LIST shows no line for such a
    # file, as it looks for the mark in the last two sectors of the file.)
    block = program + loader + bytes(data)
    first = TRD_BASIC_SECTORS * 256
    files = [trd.TrdFile('SEADRAG', 'B', block[:first], len(basic) + len(variables), length=len(basic))]
    tail = block[first:]
    for i in range(0, len(tail), first):
        files.append(trd.TrdFile('SEADRAG', str(i // first), tail[i:i + first], 0))
    out = os.path.join(BUILD, 'SeaDragon.trd')
    open(out, 'wb').write(trd.build(files, truncate=truncate))
    return out


OPUS_FORMATS = {  # name: (opd format, image type); the same file "run" on both; no GS data
    'sd': ('sd', '.opd'),       # SD: the standard 184320-byte .opd
    'dd': ('dd', '.dsk'),       # DD: always DSK
}


def opus_boot_stub(loader_len, org):
    """15-byte position independent stub placed in front of the loader in the
    BASIC variables area: entered by RANDOMIZE USR with BC = its own address,
    it copies the loader to `org` backwards (the areas overlap) and starts it."""
    stub_len = 15
    hl = stub_len - 1 + loader_len          # + BC = last byte of the loader
    de = org - 1 + loader_len
    return bytes([0x21, hl & 255, hl >> 8,  # ld hl,nn
                  0x09,                     # add hl,bc
                  0x11, de & 255, de >> 8,  # ld de,nn
                  0x01, loader_len & 255, loader_len >> 8,  # ld bc,nn
                  0xED, 0xB8,               # lddr
                  0xC3, org & 255, org >> 8])  # jp org


def opus_file(syms):
    """The Opus Discovery monoblock "run" (bytes incl. its 7-byte header), described by
    platform/opus/disk.txt: the BASIC part (the loader in its variables) and, from the
    next 512-byte boundary of the file, the data at the offsets the assembler computed
    in 512-byte units. 512-aligned within the file, so the same file works on SD
    (256-byte sectors) and DD (512-byte sectors) disks - and when copied from one to the
    other. On SD the data start one sector after the BASIC part when its last 256 bytes
    end in the middle of a 512-byte unit: the loader learns that from OpusPadu."""
    loader = bytearray(read_file('bin:loader_opus.C'))
    org = syms['LOADER_ORG']
    padu_at = syms['LoaderOpus.OpusPadu'] + 1 - syms['LoaderOpus.LoaderStart']   # ld de,nn: the low byte of nn
    data = bytearray()

    def place(offset, blob, what):
        start = offset * 512
        if len(data) < start:
            data.extend(bytes(start - len(data)))
        if len(data) > start:
            sys.exit('error: %s overlaps the previous file in the Opus monoblock' % what)
        data.extend(blob)
        data.extend(bytes(-len(data) % 512))

    def head():
        open(os.path.join(BIN, 'boot_opus.C'), 'wb').write(opus_boot_stub(len(loader), org) + bytes(loader))
        basic, variables, autostart = read_basic(src_basic, syms)
        if 23755 + len(basic) + 15 >= org:      # VARS must stay below the loader's home for the backward copy
            sys.exit('error: the Opus boot stub would overlap LOADER_ORG')
        program = basic + variables + bytes([0x80])          # 0x80: end of the variables
        header = bytes([0]) + len(program).to_bytes(2, 'little') + \
            (autostart if autostart is not None else 0x8000).to_bytes(2, 'little') + len(basic).to_bytes(2, 'little')
        return header + program

    src_basic = None
    layout = open(os.path.join(ROOT, 'platform', 'opus', 'disk.txt'), encoding='utf-8').read()
    layout = layout.replace('{@.', '{LoaderOpus.')
    for line in layout.splitlines():
        fields = expand(line.split('#', 1)[0], syms).split()
        if not fields:
            continue
        key, src = fields[0], fields[1]
        if key == 'BASIC':
            src_basic = src
        else:
            place(int(key), read_file(src), src)
    first = head()
    padu = 2 * ((len(first) + 511) // 512) - (len(first) + 255) // 256
    loader[padu_at] = padu
    first = head()                              # (same length: only that byte differs)
    first += bytes(-len(first) % 512)
    return first + bytes(data)


def pack_opus(syms):
    """The same file "run" on an SD disk (.opd) and on a DD disk (.dsk)."""
    run = opus_file(syms)
    outs = []
    for fmt, (opdfmt, ext) in OPUS_FORMATS.items():
        disk = opd.OPD.new(opdfmt, 'SEADRAGON')
        try:
            disk.add_raw('run', run)
        except ValueError as e:
            sys.exit('error: Opus %s disk: %s' % (fmt, e))
        out = os.path.join(BUILD, 'SeaDragon_opus_%s%s' % (fmt, ext))
        disk.save(out)
        outs.append(out)
    return outs


def mgt_file(gs_parts, syms):
    """The MGT monoblock "SeaDragon" (header + BASIC part + data), described by
    platform/mgt/disk.txt: the BASIC part carries the stub and the loader in its
    variables; the data follow it directly, inside the same file, at the TR-DOS
    offsets (256-byte units from the end of the BASIC part). Returns (header, payload)."""
    loader = read_file('bin:loader_mgt.C')
    org = syms['LOADER_ORG']
    open(os.path.join(BIN, 'boot_mgt.C'), 'wb').write(opus_boot_stub(len(loader), org) + loader)
    data = bytearray()
    src_basic = None

    def place(offset, blob, what):
        start = offset * 256
        if len(data) < start:
            data.extend(bytes(start - len(data)))
        if len(data) > start:
            sys.exit('error: %s overlaps the previous file in the MGT monoblock' % what)
        data.extend(blob)

    for fields in read_layout(os.path.join(ROOT, 'platform', 'mgt', 'disk.txt'), syms):
        key, src = fields[0], fields[-1]
        if key == 'BASIC':
            src_basic = src
        elif key == '@gs':
            for part, offset in gs_parts:
                place(syms['OFS_GSDATA'] + offset, read_file('gs:' + part + '.C'), part)
        else:
            place(int(key), read_file(src), src)
    basic, variables, autostart = read_basic(src_basic, syms)
    if 23755 + len(basic) + 15 >= org:
        sys.exit('error: the MGT boot stub would overlap LOADER_ORG')
    program = basic + variables + bytes([0x80])         # 0x80: end of the variables
    header = mgt.MGT.header(0, len(program), 23755, len(basic),
                            autostart if autostart is not None else 0x8000)
    return header, header + program + bytes(data)


def mgt_system_files():
    """System files to put on the disk, so that RUN boots it: from the template disks
    in $SEADRAGON_MGT_SYS (separated by os.pathsep), every CODE file named +SYS*
    (G+DOS, +D), SYS* (GDOS, DISCiPLE) or Uni-Dos*. None are shipped with the game."""
    out = []
    for path in filter(None, os.environ.get('SEADRAGON_MGT_SYS', '').split(os.pathsep)):
        t = mgt.MGT(path)
        for f in t.files():
            name = f['name'].upper()
            if f['type'] == 4 and name.startswith(('+SYS', 'SYS', 'UNI-DOS')) and                     not any(o[0].upper() == name for o in out):
                data = bytearray(t.file_bytes(f))
                # STPRAT (@3, step rate in ms): at least 12. A "+SYS 2a" saved with 8
                # hangs in emulators that model the drive mechanics (Spectaculator).
                # Uni-DOS keeps a checksum in its file: left alone.
                stp = {'+SYS': 9 + 3, 'SYS': 9 + 0x298 + 3}.get(
                    '+SYS' if name.startswith('+SYS') else 'SYS' if name.startswith('SYS') else None)
                if stp is not None and data[stp] < 12:
                    print('  %s: step rate %d ms -> 12 ms' % (f['name'].strip(), data[stp]))
                    data[stp] = 12
                out.append((f['name'], bytes(data), f['hdr'], f['entry'][210:211]))
    return out


def pack_mgt(gs_parts, syms):
    """build/SeaDragon.mgt: "auto" (LOAD d1"SeaDragon") and the monoblock "SeaDragon".
    With $SEADRAGON_MGT_SYS also build/SeaDragon_boot.mgt with the DOS system files
    copied from the template disks, so that RUN boots it."""
    header, payload = mgt_file(gs_parts, syms)
    prog, variables, autostart = read_basic('platform/mgt/auto.bas', syms)
    outs = []
    systems = mgt_system_files()
    for name, sysfiles in [('SeaDragon.mgt', [])] + ([('SeaDragon_boot.mgt', systems)] if systems else []):
        disk = mgt.MGT()
        for fname, data, hdr, hi in sysfiles:
            disk.add(fname, 4, data, hdr, extra={210: hi})
        disk.add_basic('auto', prog, autostart if autostart is not None else 0x8000)
        disk.add('SeaDragon', 1, payload, header[0:9])
        out = os.path.join(BUILD, name)
        disk.save(out)
        outs.append(out)
    return outs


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
        if not changed:
            break
    else:
        sys.exit('error: packed sizes do not settle')
    syms = read_symbols()
    print('* writing TR-DOS image')
    print('  ' + rel(pack_trd(parts, syms, truncate=not args.full_disk)))
    print('* writing Opus Discovery images')
    print('  ' + '  '.join(rel(x) for x in pack_opus(syms)))
    print('* writing MGT (+D / DISCiPLE) images')
    print('  ' + '  '.join(rel(x) for x in pack_mgt(parts, syms)))
    print('* writing tape images')
    print('  ' + rel(pack_tape(parts, syms, with_gs=False)))
    print('  ' + rel(pack_tape(parts, syms, with_gs=True)))


if __name__ == '__main__':
    main()
