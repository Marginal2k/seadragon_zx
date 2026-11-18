r"""ZX Spectrum 48 BASIC tokenizer / detokenizer.

Text format (UTF-8/ASCII, one program line per text line):
    10 CLEAR VAL "24575": RESTORE
Keywords are written in upper case and separated by spaces; spaces next to a
keyword are not stored (exactly like the Spectrum editor does).  Every numeric
literal outside a string gets its hidden 5-byte form (0x0E + float), as the
ROM does.  Text after REM is tokenized too, because TR-DOS commands are written
as "RANDOMIZE USR 15619: REM : LOAD ..." and must be stored tokenized.
\xNN gives a raw byte, also inside strings: VAL "\xBE23627" is VAL "PEEK 23627"
with PEEK as a token, as VAL needs it.  Lines starting with '#' are comments.
Directives (used to reproduce programs saved to tape after they were run):
    !autostart <line>     autostart line written to the tape header
    !vars <hex bytes>     contents of the variables area saved with the program

usage:
    python zxbasic.py tokenize   <in.bas> <out.bin>
    python zxbasic.py detokenize <in.bin> [out.bas]
"""
import re
import sys

TOKENS = (
    "RND INKEY$ PI FN POINT SCREEN$ ATTR AT TAB VAL$ CODE VAL LEN SIN COS TAN ASN ACS ATN LN "
    "EXP INT SQR SGN ABS PEEK IN USR STR$ CHR$ NOT BIN OR AND <= >= <> LINE THEN TO STEP "
    "DEF_FN CAT FORMAT MOVE ERASE OPEN_# CLOSE_# MERGE VERIFY BEEP CIRCLE INK PAPER FLASH BRIGHT "
    "INVERSE OVER OUT LPRINT LLIST STOP READ DATA RESTORE NEW BORDER CONTINUE DIM REM FOR "
    "GO_TO GO_SUB INPUT LOAD LIST LET PAUSE NEXT POKE PRINT PLOT RUN SAVE RANDOMIZE IF CLS "
    "DRAW CLEAR RETURN COPY"
).split()
TOKENS = [t.replace('_', ' ') for t in TOKENS]
FIRST = 0xA5
BY_TEXT = {t: FIRST + i for i, t in enumerate(TOKENS)}
# longest first so that e.g. "GO TO" wins over "TO", "<=" over "<"
ORDERED = sorted(BY_TEXT, key=len, reverse=True)


def zx_float(value):
    """5-byte Spectrum number; small integers use the integer form, as the ROM does."""
    if value == int(value) and -65535 <= value <= 65535:
        v = int(value)
        sign = 0xFF if v < 0 else 0x00
        v &= 0xFFFF if v >= 0 else 0xFFFF
        if sign:
            v = (v + 0x10000) & 0xFFFF
        return bytes([0, sign, v & 0xFF, v >> 8, 0])
    raise ValueError('only integers are supported: %r' % value)


def tokenize_line(text):
    out = bytearray()
    i = 0
    in_rem = False
    while i < len(text):
        c = text[i]
        if in_rem:
            out += c.encode('latin1')
            i += 1
            continue
        if c == '"':
            j = text.index('"', i + 1)
            out += re.sub(r'\\x([0-9A-Fa-f]{2})', lambda m: chr(int(m.group(1), 16)),
                          text[i:j + 1]).encode('latin1')
            i = j + 1
            continue
        if c == ' ':
            i += 1
            continue
        if c == '\\':  # \xNN escape for raw bytes
            out.append(int(text[i + 2:i + 4], 16))
            i += 4
            continue
        for kw in ORDERED:
            if text.startswith(kw, i):
                end = i + len(kw)
                # alphabetic keywords must not be glued to a following letter
                if kw[-1].isalpha() and end < len(text) and text[end].isalpha() and not kw.endswith('$'):
                    continue
                out.append(BY_TEXT[kw])
                i = end
                break
        else:
            m = re.match(r'\d+(\.\d+)?', text[i:])
            if m and not (out and (chr(out[-1]).isalpha() if out[-1] < 128 else False)):
                out += m.group(0).encode('latin1') + b'\x0e' + zx_float(float(m.group(0)))
                i += len(m.group(0))
            else:
                out += c.encode('latin1')
                i += 1
    return bytes(out) + b'\r'


def tokenize(source):
    """Program bytes only (no variables)."""
    return parse(source)[0]


def parse(source):
    """Return (program, variables, autostart line or None)."""
    prog = bytearray()
    variables = b''
    autostart = None
    for raw in source.splitlines():
        line = raw.rstrip()
        if not line or line.lstrip().startswith('#'):
            continue
        if line.startswith('!vars'):
            variables += bytes.fromhex(line[5:])
            continue
        if line.startswith('!autostart'):
            autostart = int(line[10:])
            continue
        m = re.match(r'\s*(\d+)\s?(.*)$', line)
        num, body = int(m.group(1)), m.group(2)
        data = tokenize_line(body)
        prog += bytes([num >> 8, num & 0xFF, len(data) & 0xFF, len(data) >> 8]) + data
    return bytes(prog), variables, autostart


def detokenize(data):
    lines = []
    i = 0
    while i + 4 <= len(data):
        num = data[i] << 8 | data[i + 1]
        if num > 9999:
            break
        ln = data[i + 2] | data[i + 3] << 8
        body = data[i + 4:i + 4 + ln]
        s = ''
        j = 0
        in_str = False
        while j < len(body):
            c = body[j]
            if c == 0x0E and not in_str:
                j += 6
                continue
            if c == 0x0D:
                j += 1
                continue
            if c == 0x22:
                in_str = not in_str
            if c >= FIRST and not in_str:
                kw = TOKENS[c - FIRST]
                s = s.rstrip(' ') + (' ' if s else '') + kw + ' '
            elif 32 <= c < 127:
                s += chr(c)
            else:
                s += '\\x%02X' % c
            j += 1
        lines.append('%d %s' % (num, s.strip()))
        i += 4 + ln
    if i < len(data):
        lines.append('!vars ' + data[i:].hex(' '))
    return '\n'.join(lines) + '\n'


if __name__ == '__main__':
    cmd = sys.argv[1]
    if cmd == 'tokenize':
        open(sys.argv[3], 'wb').write(tokenize(open(sys.argv[2], encoding='utf-8').read()))
    elif cmd == 'detokenize':
        text = detokenize(open(sys.argv[2], 'rb').read())
        if len(sys.argv) > 3:
            open(sys.argv[3], 'w', encoding='utf-8', newline='\n').write(text)
        else:
            sys.stdout.write(text)
    else:
        sys.exit(__doc__)
