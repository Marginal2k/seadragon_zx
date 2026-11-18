#!/usr/bin/env python3
"""Sea Dragon build script.

    python build.py              build build/SeaDragon.trd, .tzx and .tap
    python build.py --verify     ...and compare them with the 2010 release
    python build.py --clean      remove the build directory

Requirements: Python 3.8+, sjasmplus 1.20+ (https://github.com/z00m128/sjasmplus)
and the MegaLZ packer (tools/bin/MegaLZ.exe; on Linux/macOS it is run via wine
unless a native `megalz` is found in PATH).

Locations of the tools can be overridden with the SJASMPLUS and MEGALZ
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


def pack_gs(tool):
    """assets/gs/xNN.(mod|raw) -> build/gs/xNN_<part>.C : split, delta-encode, MegaLZ."""
    os.makedirs(GS, exist_ok=True)
    parts = []
    for name in gs_sources():
        data = open(os.path.join(ROOT, 'assets', 'gs', name), 'rb').read()
        base = os.path.splitext(name)[0]
        for k in range(0, len(data), GS_PART_SIZE):
            part = '%s_%d' % (base, k // GS_PART_SIZE)
            raw = os.path.join(GS, part + '.dta')
            open(raw, 'wb').write(delta_encode(data[k:k + GS_PART_SIZE]))
            megalz(tool, raw, os.path.join(GS, part + '.C'))
            os.remove(raw)
            parts.append(part)
    return parts


def pack_screens(tool):
    os.makedirs(GEN, exist_ok=True)
    for s in SCREENS:
        megalz(tool, os.path.join(ROOT, 'assets', 'screens', s), os.path.join(GEN, s + '.mlz'))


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
    ap.add_argument('--verify', action='store_true', help='compare the image with the original release')
    ap.add_argument('--clean', action='store_true', help='remove the build directory and exit')
    ap.add_argument('--lang', default='en', help='text language (directory in src/lang)')
    ap.add_argument('--no-gap-fill', action='store_true',
                    help='leave unused memory gaps zeroed instead of reproducing the release garbage')
    ap.add_argument('--full-disk', action='store_true', help='write a full 640K image instead of a truncated one')
    ap.add_argument('-D', dest='defines', action='append', default=[], help='extra sjasmplus define')
    args = ap.parse_args()

    if args.clean:
        shutil.rmtree(BUILD, ignore_errors=True)
        return
    sjasm = find_tool('SJASMPLUS', ['sjasmplus'], [r'C:\sjasmplus\sjasmplus.exe'])
    mlz = find_tool('MEGALZ', ['megalz'], [os.path.join(ROOT, 'tools', 'bin', 'MegaLZ.exe')])
    defines = list(args.defines)
    if args.no_gap_fill:
        defines.append('NO_GAP_FILL')

    os.makedirs(BUILD, exist_ok=True)
    print('* packing screens')
    pack_screens(mlz)
    print('* packing General Sound data')
    parts = pack_gs(mlz)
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
