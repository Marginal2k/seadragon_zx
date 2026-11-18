#!/usr/bin/env python3
"""Sea Dragon build script.

    python build.py              build build/SeaDragon.trd, .tzx and .tap
    python build.py --verify     ...and compare them with the 2010 release
    python build.py --clean      remove the build directory

Requirements: Python 3.8+, sjasmplus 1.20+ (https://github.com/z00m128/sjasmplus)
and a packer:
  * ZX0 (default)  - `zx0` in PATH or tools/bin/zx0.exe  (https://github.com/einar-saukas/ZX0)
  * MegaLZ         - tools/bin/MegaLZ.exe, used by --packer megalz and --verify:
                     the 2010 release was packed with MegaLZ.
On Linux/macOS the bundled .exe files are run via wine unless a native tool is in PATH.
Locations of the tools can be overridden with the SJASMPLUS, ZX0 and MEGALZ
environment variables.
"""
import argparse
import hashlib
import os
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

GS_PART_SIZE = 30000                  # must fit the loader buffer at GENERAL_SOUND_LOADER_DATA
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
    """Compresses a file with ZX0 or MegaLZ (the packer runs in dst's directory)."""

    def __init__(self, kind):
        self.kind = kind
        if kind == 'zx0':
            self.tool = find_tool('ZX0', ['zx0'], [os.path.join(ROOT, 'tools', 'bin', 'zx0.exe')])
        else:
            self.tool = find_tool('MEGALZ', ['megalz'], [os.path.join(ROOT, 'tools', 'bin', 'MegaLZ.exe')])

    def pack(self, src, dst):
        """Pack with a cache in build/cache keyed by packer + input (ZX0 is slow on big samples)."""
        data = open(src, 'rb').read()
        key = hashlib.sha1(self.kind.encode() + b':' + data).hexdigest()
        cached = os.path.join(BUILD, 'cache', key)
        if not os.path.exists(cached):
            os.makedirs(os.path.dirname(cached), exist_ok=True)
            tmp = cached + '.tmp'
            if self.kind == 'megalz':
                megalz(self.tool, src, tmp)
            else:
                work = tmp + '.in'
                shutil.copyfile(src, work)
                if os.path.exists(tmp):
                    os.remove(tmp)
                run(self.tool + ['-f', os.path.basename(work), os.path.basename(tmp)], cwd=os.path.dirname(tmp))
                os.remove(work)
            os.replace(tmp, cached)
        shutil.copyfile(cached, dst)

    def pack_with_length(self, src, dst):
        """Packed data for the GS loader: ZX0 parts carry a 2-byte length prefix
        (the MegaLZ loader finds the end of the stream by itself)."""
        self.pack(src, dst)
        if self.kind == 'zx0':
            data = open(dst, 'rb').read()
            open(dst, 'wb').write(len(data).to_bytes(2, 'little') + data)


def megalz(tool, src, dst):
    """Pack src into dst with MegaLZ (the packer writes next to its input, so work in dst's dir)."""
    tmp = dst + '.in'
    shutil.copyfile(src, tmp)
    run(tool + [os.path.basename(tmp), os.path.basename(dst)], cwd=os.path.dirname(dst))
    os.remove(tmp)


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
    """assets/gs/xNN.(mod|raw) -> build/gs/xNN_<part>.C : split, delta-encode, pack."""
    os.makedirs(GS, exist_ok=True)
    parts = []
    for name in gs_sources():
        data = open(os.path.join(ROOT, 'assets', 'gs', name), 'rb').read()
        base = os.path.splitext(name)[0]
        for k in range(0, len(data), GS_PART_SIZE):
            part = '%s_%d' % (base, k // GS_PART_SIZE)
            raw = os.path.join(GS, part + '.dta')
            open(raw, 'wb').write(delta_encode(data[k:k + GS_PART_SIZE]))
            packer.pack_with_length(raw, os.path.join(GS, part + '.C'))
            os.remove(raw)
            parts.append(part)
    return parts


def check_gs_loader(parts, bas_path):
    """boot_gs.bas lists, per sound, how many parts to load (DATA "s","20","0","1",...: last part index).
    Make sure it matches the parts produced from assets/gs."""
    import re
    counts = {}
    for p in parts:
        base, idx = p.rsplit('_', 1)
        counts[base] = max(counts.get(base, 0), int(idx))
    text = open(bas_path, encoding='utf-8').read()
    for m in re.finditer(r'DATA\s+((?:"[^"]*"\s*,?\s*)+)', text):
        items = re.findall(r'"([^"]*)"', m.group(1))
        prefix, n, last = items[0], int(items[1]), [int(x) for x in items[2:]]
        want = [counts.get('%s%02d' % (prefix, i), None) for i in range(1, n + 1)]
        if want != last or len([b for b in counts if b.startswith(prefix)]) != n:
            sys.exit('error: %s: DATA "%s" lists %d sounds with last parts %s, but assets/gs gives %s'
                     % (rel(bas_path), prefix, n, last, want))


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


def read_layout(path):
    for line in open(path, encoding='utf-8'):
        line = line.split('#', 1)[0].split()
        if line:
            yield line


def source_path(src):
    if src.startswith('bin:'):
        return os.path.join(BIN, src[4:])
    if src.startswith('gs:'):
        return os.path.join(GS, src[3:])
    return os.path.join(ROOT, src)


def read_file(src):
    return open(source_path(src), 'rb').read()


def pack_trd(gs_parts, truncate):
    """Disk image described by platform/trdos/disk.txt."""
    files = []
    for fields in read_layout(os.path.join(ROOT, 'platform', 'trdos', 'disk.txt')):
        name, ftype = fields[0], fields[1]
        if name == '@gs':
            for p in gs_parts:
                files.append(trd.TrdFile(p, 'C', read_file('gs:' + p + '.C'), int(fields[2])))
        elif ftype == 'B':
            prog = zxbasic.tokenize(open(source_path(fields[3]), encoding='utf-8').read())
            files.append(trd.TrdFile(name, 'B', prog, len(prog)))
        else:
            files.append(trd.TrdFile(name, ftype, read_file(fields[3]), int(fields[2])))
    out = os.path.join(BUILD, 'SeaDragon.trd')
    open(out, 'wb').write(trd.build(files, truncate=truncate))
    return out


def pack_tape(gs_parts):
    """Tape images (.tzx and .tap) described by platform/tape/tape.txt."""
    tape = tzx.Tape()
    for line in open(os.path.join(ROOT, 'platform', 'tape', 'tape.txt'), encoding='utf-8'):
        if line.startswith('!text '):
            tape.text(line[6:].strip())
            continue
        fields = line.split('#', 1)[0].split()
        if not fields:
            continue
        name, ftype, start, pause = fields[0], fields[1], fields[2], int(fields[3])
        if name.startswith('@gs:'):
            for p in gs_parts:
                if p.startswith(name[4:]):
                    tape.add(tzx.code(p, read_file('gs:' + p + '.C'), int(start)), pause)
        elif ftype == 'B':
            prog, variables, autostart = zxbasic.parse(open(source_path(fields[4]), encoding='utf-8').read())
            tape.add(tzx.program(name, prog, variables, autostart), pause)
        else:
            tape.add(tzx.code(name, read_file(fields[4]), int(start)), pause)
    out = os.path.join(BUILD, 'SeaDragon.tzx')
    open(out, 'wb').write(tape.tzx())
    open(os.path.join(BUILD, 'SeaDragon.tap'), 'wb').write(tape.tap())
    return out


def verify_trd(image_path):
    ref_dir = os.path.join(ROOT, 'reference')
    want = open(os.path.join(ref_dir, 'SeaDragon.trd.sha256')).read().split()[0]
    image = open(image_path, 'rb').read()
    got = hashlib.sha256(image).hexdigest()
    if got == want:
        print('verify: OK, SeaDragon.trd is identical to the 2010 release (sha256 %s)' % got[:16])
        return True
    print('verify: FAILED, SeaDragon.trd differs from the 2010 release')
    ref = {}
    for line in open(os.path.join(ref_dir, 'files.md5')):
        md5, name = line.split()
        ref[name] = md5
    seen = set()
    for name, ext, start, length, data in trd.read(image):
        key = '%s.%s' % (name, ext)
        seen.add(key)
        md5 = hashlib.md5(data[:length]).hexdigest()
        if key not in ref:
            print('  extra file   %s' % key)
        elif ref[key] != md5:
            print('  differs      %s' % key)
    for key in ref:
        if key not in seen:
            print('  missing      %s' % key)
    return False


def verify_tzx(path):
    want = open(os.path.join(ROOT, 'reference', 'SeaDragon.tzx.sha256')).read().split()[0]
    got = hashlib.sha256(open(path, 'rb').read()).hexdigest()
    if got == want:
        print('verify: OK, SeaDragon.tzx is identical to the 2010 release (sha256 %s)' % got[:16])
        return True
    print('verify: FAILED, SeaDragon.tzx differs from the 2010 release')
    return False


def main():
    ap = argparse.ArgumentParser(description='Build Sea Dragon')
    ap.add_argument('--verify', action='store_true',
                    help='build the release profile (MegaLZ, gap fill) and compare with the 2010 release')
    ap.add_argument('--packer', choices=['zx0', 'megalz'], default='zx0', help='compressor (default: zx0)')
    ap.add_argument('--clean', action='store_true', help='remove the build directory and exit')
    ap.add_argument('--lang', default='en', help='text language (directory in src/lang)')
    ap.add_argument('--full-disk', action='store_true', help='write a full 640K image instead of a truncated one')
    ap.add_argument('-D', dest='defines', action='append', default=[], help='extra sjasmplus define')
    args = ap.parse_args()

    if args.clean:
        shutil.rmtree(BUILD, ignore_errors=True)
        return
    sjasm = find_tool('SJASMPLUS', ['sjasmplus'], [r'C:\sjasmplus\sjasmplus.exe'])
    if args.verify:
        if args.lang != 'en' or args.full_disk or args.defines:
            sys.exit('error: --verify builds the original release profile only')
        args.packer = 'megalz'
    packer = Packer(args.packer)
    defines = list(args.defines)
    if args.packer == 'megalz':
        defines.append('PACKER_MEGALZ')
    if not args.verify:
        defines.append('NO_GAP_FILL')    # gap garbage is reproduced for the release profile only

    os.makedirs(BUILD, exist_ok=True)
    print('* packing screens (%s)' % args.packer)
    pack_screens(packer)
    print('* packing General Sound data')
    parts = pack_gs(packer)
    for bas in ('platform/trdos/boot_gs.bas', 'platform/tape/boot_gs.bas'):
        check_gs_loader(parts, os.path.join(ROOT, bas))
    print('* converting graphics assets')
    convert_assets()
    print('* assembling')
    assemble(sjasm, args.lang, defines)
    print('* writing TR-DOS image')
    image = pack_trd(parts, truncate=not args.full_disk)
    print('  ' + rel(image))
    print('* writing tape images')
    tape = pack_tape(parts)
    print('  ' + rel(tape) + ', ' + rel(tape)[:-4] + '.tap')
    if args.verify:
        ok = verify_trd(image) if not args.full_disk else True
        ok = verify_tzx(tape) and ok
        if not ok:
            sys.exit(1)


if __name__ == '__main__':
    main()
