"""Minimal TZX / TAP writer: standard-speed ROM blocks and text descriptions."""
import struct

TZX_SIGNATURE = b'ZXTape!\x1a'
TZX_VERSION = (1, 13)
HEADER_PAUSE_MS = 1000

TYPE_PROGRAM = 0
TYPE_CODE = 3


def _block(flag, payload):
    data = bytes([flag]) + payload
    x = 0
    for b in data:
        x ^= b
    return data + bytes([x])


def header(ftype, name, length, param1, param2):
    if len(name) > 10:
        raise ValueError('tape name too long: %s' % name)
    return _block(0x00, struct.pack('<B10sHHH', ftype, name.ljust(10).encode('latin1'),
                                    length, param1 & 0xFFFF, param2 & 0xFFFF))


def program(name, prog, variables=b'', autostart=None):
    """Header + data blocks of a BASIC program (autostart None = no autostart)."""
    body = prog + variables
    line = 0x8000 if autostart is None else autostart
    return [header(TYPE_PROGRAM, name, len(body), line, len(prog)), _block(0xFF, body)]


def code(name, data, start):
    return [header(TYPE_CODE, name, len(data), start, 0x8000), _block(0xFF, data)]


class Tape:
    def __init__(self):
        self.items = []          # ('data', bytes, pause_ms) or ('text', str)

    def add(self, blocks, pause_ms):
        """Add a header+data pair; the header is followed by the standard pause."""
        hdr, data = blocks
        self.items.append(('data', hdr, HEADER_PAUSE_MS))
        self.items.append(('data', data, pause_ms))

    def add_data(self, data, pause_ms=1000):
        """Headerless data block (flag #FF), as loaded by LD-BYTES from a machine-code loader."""
        self.items.append(('data', _block(0xFF, data), pause_ms))

    def text(self, s):
        self.items.append(('text', s))

    def tzx(self):
        out = bytearray(TZX_SIGNATURE + bytes(TZX_VERSION))
        for item in self.items:
            if item[0] == 'data':
                _, data, pause = item
                out += struct.pack('<BHH', 0x10, pause, len(data)) + data
            else:
                t = item[1].encode('latin1')
                out += bytes([0x30, len(t)]) + t
        return bytes(out)

    def tap(self):
        out = bytearray()
        for item in self.items:
            if item[0] == 'data':
                out += struct.pack('<H', len(item[1])) + item[1]
        return bytes(out)
