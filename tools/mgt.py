"""MGT +D / DISCiPLE disk images (.mgt, 819200 or 409600 bytes).

Layout (G+DOS / GDOS):
  * 2 sides x 80 (or 40) tracks x 10 sectors x 512 bytes; the image stores
    cylinder 0 side 0, cylinder 0 side 1, cylinder 1 side 0, ...
  * a "track byte" is the cylinder + 128 for side 1; sectors are 1..10;
  * directory: tracks 0-3 of side 0, two 256-byte entries per sector, 80 files;
  * every sector of a file carries 510 data bytes and a link (next track,
    sector) in bytes 510-511; the last sector has 0,0;
  * allocation order (G+DOS MK_ALLOC): side 0 tracks 4..N-1, then side 1
    tracks 0..N-1; the sector allocation bitmap (entry bytes 15..209) has one
    bit per sector in exactly that order.

    python mgttool.py new  disk.mgt [--sys template.mgt] [--tracks 40]
    python mgttool.py cat  disk.mgt
    python mgttool.py add  disk.mgt name file.bin --code 32768 [--run 32768]
    python mgttool.py addbas disk.mgt name prog.bas --line 10
    python mgttool.py get  disk.mgt name out.bin
    python mgttool.py chain disk.mgt name
"""
import os, re, struct, sys

SPT, BPS, DATA = 10, 512, 510
TYPES = {0: 'ERASED', 1: 'BAS', 2: 'D.ARRAY', 3: '$.ARRAY', 4: 'CDE', 5: 'SNP 48k', 6: 'MD.FILE',
         7: 'SCREEN$', 8: 'SPECIAL', 9: 'SNP 128k', 10: 'OPENTYPE', 11: 'EXECUTE'}
HERE = os.path.dirname(os.path.abspath(__file__))


class MGT:
    def __init__(self, data=None, tracks=80):
        if data is None:
            data = bytes(2 * tracks * SPT * BPS)
        if isinstance(data, str):
            data = open(data, 'rb').read()
        self.d = bytearray(data)
        if len(self.d) not in (819200, 409600):
            raise ValueError('not an MGT image: %d bytes' % len(self.d))
        self.tracks = len(self.d) // (2 * SPT * BPS)

    # ------------------------------------------------------------ geometry
    def offset(self, track, sector):
        cyl, side = track & 0x7F, track >> 7
        if cyl >= self.tracks or not 1 <= sector <= SPT:
            raise ValueError('bad track/sector %d/%d' % (track, sector))
        return ((cyl * 2 + side) * SPT + sector - 1) * BPS

    def sector(self, track, sector):
        o = self.offset(track, sector)
        return self.d[o:o + BPS]

    def put_sector(self, track, sector, data):
        o = self.offset(track, sector)
        self.d[o:o + BPS] = bytes(data).ljust(BPS, b'\0')

    def order(self):
        """All data sectors in G+DOS allocation (and bitmap) order."""
        for t in list(range(4, self.tracks)) + [128 + c for c in range(self.tracks)]:
            for s in range(1, SPT + 1):
                yield t, s

    def bit(self, track, sector):
        """Bitmap index of a data sector (None for the directory)."""
        if track < 128:
            if track < 4: return None
            ti = track - 4
        else:
            ti = self.tracks - 4 + (track - 128)
        return ti * SPT + sector - 1

    # ------------------------------------------------------------ directory
    def entry_pos(self, slot):
        """slot 0..79 -> (track, sector, half)."""
        idx = slot // 2
        return idx // SPT, idx % SPT + 1, slot % 2

    def entry(self, slot):
        t, s, h = self.entry_pos(slot)
        o = self.offset(t, s) + h * 256
        return self.d[o:o + 256]

    def put_entry(self, slot, e):
        t, s, h = self.entry_pos(slot)
        o = self.offset(t, s) + h * 256
        self.d[o:o + 256] = bytes(e)

    def files(self):
        out = []
        for slot in range(80):
            e = self.entry(slot)
            if e[0] == 0:
                continue
            out.append(dict(slot=slot, num=slot + 1, type=e[0] & 0x3F, name=e[1:11].decode('latin-1'),
                            sectors=e[11] * 256 + e[12], track=e[13], sec=e[14],
                            hdr=bytes(e[211:220]), len=e[212] | e[213] << 8 | e[210] << 16,
                            addr=e[214] | e[215] << 8, p2=e[216] | e[217] << 8, p3=e[218] | e[219] << 8,
                            entry=bytes(e)))
        return out

    @staticmethod
    def pad_name(name):
        b = name.encode('latin-1') if isinstance(name, str) else bytes(name)
        if len(b) > 10:
            raise ValueError('name longer than 10: %r' % name)
        return b.ljust(10, b' ')

    def find(self, name):
        n = self.pad_name(name).lower()
        for f in self.files():
            if f['name'].encode('latin-1').lower() == n:
                return f
        return None

    def used(self):
        u = set()
        for f in self.files():
            e = f['entry']
            for t, s in self.order():
                b = self.bit(t, s)
                if e[15 + b // 8] >> (b % 8) & 1:
                    u.add((t, s))
        return u

    def free_sectors(self):
        u = self.used()
        return [ts for ts in self.order() if ts not in u]

    def chain(self, f):
        t, s, out = f['track'], f['sec'], []
        while (t, s) != (0, 0) and len(out) < 2000:
            out.append((t, s))
            sec = self.sector(t, s)
            t, s = sec[510], sec[511]
        return out

    def file_bytes(self, f):
        """The file's bytes as stored (with the 9-byte header for BASIC/CODE...),
        following the chain; cut to the header length when the type has one."""
        data = b''.join(bytes(self.sector(t, s)[:DATA]) for t, s in self.chain(f))
        if f['type'] in (1, 2, 3, 4, 7):
            return data[:9 + f['len']]
        return data

    # ------------------------------------------------------------ writing
    def write_chain(self, payload, sectors=None, nsec=None):
        """Write payload as a linked chain into the given (track, sector) list
        (default: the first free ones in allocation order). nsec: total chain
        length (>= the payload's), extra sectors are zero."""
        need = max(1, -(-len(payload) // DATA))
        nsec = max(need, nsec or 0)
        if sectors is None:
            sectors = self.free_sectors()[:nsec]
        if len(sectors) < nsec:
            raise ValueError('disk full')
        sectors = sectors[:nsec]
        for i, (t, s) in enumerate(sectors):
            chunk = payload[i * DATA:(i + 1) * DATA].ljust(DATA, b'\0')
            nxt = sectors[i + 1] if i + 1 < nsec else (0, 0)
            self.put_sector(t, s, chunk + bytes(nxt))
        return sectors

    def add(self, name, dtype, payload, hdr=None, slot=None, sectors=None, nsec=None, extra=None):
        """Add a file. payload = file bytes as stored on disk (headered types
        include their 9-byte header). hdr: the 9 bytes for entry 211..219."""
        if self.find(name):
            raise ValueError('file exists: %s' % name)
        if slot is None:
            slot = next(i for i in range(80) if self.entry(i)[0] == 0)
        chain = self.write_chain(payload, sectors, nsec)
        e = bytearray(256)
        e[0] = dtype
        e[1:11] = self.pad_name(name)
        e[11:13] = struct.pack('>H', len(chain))
        e[13], e[14] = chain[0]
        for t, s in chain:
            b = self.bit(t, s)
            e[15 + b // 8] |= 1 << (b % 8)
        if hdr is not None:
            e[211:220] = hdr
        if extra:
            for k, v in extra.items():
                e[k:k + len(v)] = v
        self.put_entry(slot, e)
        return chain

    @staticmethod
    def header(rom_type, length, addr, p2=0xFFFF, p3=0xFFFF):
        return struct.pack('<BHHHH', rom_type, length, addr, p2, p3)

    def add_code(self, name, data, addr, run=0, **kw):
        h = self.header(3, len(data), addr, 0xFFFF, run)
        return self.add(name, 4, h + bytes(data), h, **kw)

    def add_screen(self, name, data, **kw):
        h = self.header(3, 6912, 16384, 0xFFFF, 0)
        return self.add(name, 7, h + bytes(data), h, **kw)

    def add_basic(self, name, prog, line=0x8000, vars_len=0, tail=b'', **kw):
        """BASIC: header length = program (+variables); `tail` goes on the disk
        after it, inside the same file (the monoblock)."""
        h = self.header(0, len(prog), 23755, len(prog) - vars_len, line)
        return self.add(name, 1, h + bytes(prog) + bytes(tail), h, **kw)

    def erase(self, name):
        f = self.find(name)
        e = bytearray(f['entry']); e[0] = 0
        self.put_entry(f['slot'], e)

    def save(self, path):
        open(path, 'wb').write(self.d)


def new_disk(sys_from=None, tracks=80, sys_name=None):
    """A blank disk, optionally with the system file of a template disk: the
    first CODE file whose name starts with sys_name (default $MGT_SYSNAME, else
    +SYS / SYS), copied byte for byte. Uni-DOS's is "Uni-Dos"."""
    m = MGT(tracks=tracks)
    if sys_from:
        t = MGT(sys_from)
        pre = sys_name or os.environ.get('MGT_SYSNAME')
        pre = (pre.upper(),) if pre else ('+SYS', 'SYS')
        for f in t.files():
            if f['name'].upper().startswith(pre) and f['type'] == 4:
                data = b''.join(bytes(t.sector(a, b)[:DATA]) for a, b in t.chain(f))[:9 + f['len']]
                m.add(f['name'], 4, data, f['hdr'], extra={210: f['entry'][210:211]})
                break
        else:
            raise ValueError('no system file in ' + sys_from)
    return m


def default_sys():
    """A template disk with G+DOS: $MGT_SYS, else work/blank_gdos.mgt."""
    p = os.environ.get('MGT_SYS') or os.path.join(HERE, '..', 'work', 'blank_gdos.mgt')
    return p if os.path.exists(p) else None


# ---------------------------------------------------------------- BASIC tokeniser
TOKENS = ['RND', 'INKEY$', 'PI', 'FN', 'POINT', 'SCREEN$', 'ATTR', 'AT', 'TAB', 'VAL$', 'CODE', 'VAL',
          'LEN', 'SIN', 'COS', 'TAN', 'ASN', 'ACS', 'ATN', 'LN', 'EXP', 'INT', 'SQR', 'SGN', 'ABS',
          'PEEK', 'IN', 'USR', 'STR$', 'CHR$', 'NOT', 'BIN', 'OR', 'AND', '<=', '>=', '<>', 'LINE',
          'THEN', 'TO', 'STEP', 'DEF FN', 'CAT', 'FORMAT', 'MOVE', 'ERASE', 'OPEN #', 'CLOSE #',
          'MERGE', 'VERIFY', 'BEEP', 'CIRCLE', 'INK', 'PAPER', 'FLASH', 'BRIGHT', 'INVERSE', 'OVER',
          'OUT', 'LPRINT', 'LLIST', 'STOP', 'READ', 'DATA', 'RESTORE', 'NEW', 'BORDER', 'CONTINUE',
          'DIM', 'REM', 'FOR', 'GO TO', 'GO SUB', 'INPUT', 'LOAD', 'LIST', 'LET', 'PAUSE', 'NEXT',
          'POKE', 'PRINT', 'PLOT', 'RUN', 'SAVE', 'RANDOMIZE', 'IF', 'CLS', 'DRAW', 'CLEAR', 'RETURN',
          'COPY']
TOKMAP = {t: 0xA5 + i for i, t in enumerate(TOKENS)}
TOKORDER = sorted(TOKENS, key=len, reverse=True)


def fp_number(v):
    """Spectrum 5-byte form (small integer form when possible)."""
    if float(v).is_integer() and -65535 <= v <= 65535:
        v = int(v)
        if v >= 0:
            return bytes([0, 0, v & 255, v >> 8, 0])
        v2 = (v + 65536) & 0xFFFF
        return bytes([0, 0xFF, v2 & 255, v2 >> 8, 0])
    import math
    v = float(v)
    if v == 0:
        return bytes(5)
    s = 0x80 if v < 0 else 0
    v = abs(v)
    e = math.floor(math.log2(v)) + 1
    m = v / (2 ** e)
    mi = int(round(m * (1 << 32)))
    if mi >= 1 << 32:
        mi >>= 1; e += 1
    return bytes([e + 128, ((mi >> 24) & 0x7F) | s, (mi >> 16) & 255, (mi >> 8) & 255, mi & 255])


def tokenize_line(text):
    """One line body. {hex} inserts raw bytes; numbers get their hidden form,
    except inside strings and REM."""
    out = bytearray()
    i, in_str, in_rem = 0, False, False
    while i < len(text):
        c = text[i]
        if c == '{' and not in_str:
            j = text.index('}', i)
            out += bytes.fromhex(text[i + 1:j]); i = j + 1; continue
        if in_rem:
            out += c.encode('latin-1'); i += 1; continue
        if in_str:
            out.append(ord(c)); i += 1
            if c == '"': in_str = False
            continue
        if c == '"':
            in_str = True; out.append(34); i += 1; continue
        up = text[i:].upper()
        tok = None
        for t in TOKORDER:
            if up.startswith(t):
                if t[-1].isalpha() and i + len(t) < len(text) and (text[i + len(t)].isalnum() or text[i + len(t)] == '$'):
                    continue
                if t[0].isalpha() and i > 0 and text[i - 1].isalpha():
                    continue
                tok = t; break
        if tok:
            out.append(TOKMAP[tok]); i += len(tok)
            if tok == 'REM': in_rem = True
            while i < len(text) and text[i] == ' ' and not in_rem: i += 1
            if in_rem and i < len(text) and text[i] == ' ': i += 1
            continue
        m = re.match(r'\d+\.?\d*(e[+-]?\d+)?|\.\d+', text[i:], re.I)
        if m and not (i > 0 and (text[i - 1].isalpha() or text[i - 1] == '$')):
            s = m.group(0)
            out += s.encode(); out.append(0x0E); out += fp_number(float(s)); i += len(s); continue
        if c == ' ':
            i += 1; continue
        out.append(ord(c)); i += 1
    return bytes(out)


def basic_line(num, body_bytes):
    body = bytes(body_bytes) + b'\r'
    return struct.pack('>H', num) + struct.pack('<H', len(body)) + body


def tokenize(src):
    """src: text with 'NN statement' lines. Returns program bytes."""
    prog = bytearray()
    for raw in src.splitlines():
        if not raw.strip():
            continue
        m = re.match(r'\s*(\d+)\s?(.*)$', raw)
        prog += basic_line(int(m.group(1)), tokenize_line(m.group(2)))
    return bytes(prog)


# ---------------------------------------------------------------- CLI
def num(x):
    return int(x, 0)


def main():
    import argparse
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sp = ap.add_subparsers(dest='cmd', required=True)
    p = sp.add_parser('new'); p.add_argument('img'); p.add_argument('--sys', default='auto',
                                                                    help='template disk with +SYS (auto/none/path)')
    p.add_argument('--tracks', type=int, default=80)
    p = sp.add_parser('cat'); p.add_argument('img')
    p = sp.add_parser('add'); p.add_argument('img'); p.add_argument('name'); p.add_argument('file')
    p.add_argument('--code', type=num, default=32768); p.add_argument('--run', type=num, default=0)
    p.add_argument('--screen', action='store_true')
    p = sp.add_parser('addbas'); p.add_argument('img'); p.add_argument('name'); p.add_argument('file')
    p.add_argument('--line', type=int, default=0x8000)
    p = sp.add_parser('get'); p.add_argument('img'); p.add_argument('name'); p.add_argument('out')
    p.add_argument('--raw', action='store_true', help='keep the 9-byte header')
    p = sp.add_parser('chain'); p.add_argument('img'); p.add_argument('name')
    p = sp.add_parser('erase'); p.add_argument('img'); p.add_argument('name')
    a = ap.parse_args()
    if a.cmd == 'new':
        s = default_sys() if a.sys == 'auto' else (None if a.sys == 'none' else a.sys)
        new_disk(s, a.tracks).save(a.img)
        print('%s: %s' % (a.img, 'with ' + MGT(a.img).files()[0]['name'] if s else 'empty'))
        return
    m = MGT(a.img)
    if a.cmd == 'cat':
        for f in m.files():
            extra = ''
            if f['type'] in (1, 2, 3, 4, 7):
                extra = 'len %d addr %d' % (f['len'], f['addr'])
                if f['type'] == 1: extra += ' prog %d line %d' % (f['p2'], f['p3'])
                if f['type'] == 4 and f['p3'] not in (0, 0xFFFF): extra += ' run %d' % f['p3']
            print('%2d %-10s %4d %-8s %3d/%-2d %s' % (f['num'], f['name'], f['sectors'],
                  TYPES.get(f['type'], '?%d' % f['type']), f['track'], f['sec'], extra))
        print('free: %d sectors (%dK)' % (len(m.free_sectors()), len(m.free_sectors()) // 2))
    elif a.cmd == 'add':
        d = open(a.file, 'rb').read()
        if a.screen: m.add_screen(a.name, d)
        else: m.add_code(a.name, d, a.code, a.run)
        m.save(a.img)
    elif a.cmd == 'addbas':
        m.add_basic(a.name, tokenize(open(a.file, encoding='utf-8').read()), a.line); m.save(a.img)
    elif a.cmd == 'get':
        f = m.find(a.name); d = m.file_bytes(f)
        if not a.raw and f['type'] in (1, 2, 3, 4, 7): d = d[9:]
        open(a.out, 'wb').write(d)
    elif a.cmd == 'chain':
        print(' '.join('%d/%d' % ts for ts in m.chain(m.find(a.name))))
    elif a.cmd == 'erase':
        m.erase(a.name); m.save(a.img)


if __name__ == '__main__':
    main()
