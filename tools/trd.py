"""TR-DOS disk image (.trd) writer / reader.

Files are written one after another starting at track 1 sector 0 (track 0
holds the catalogue and the system sector), exactly like TR-DOS does when
files are saved to an empty disk.
"""
import struct

SECTOR = 256
SECTORS_PER_TRACK = 16
TRACKS = 160            # 80 tracks x 2 sides
DISK_TYPE_80DS = 0x16
TOTAL_SECTORS = TRACKS * SECTORS_PER_TRACK


class TrdFile:
    def __init__(self, name, ext, data, start, length=None):
        if len(name) > 8:
            raise ValueError('TR-DOS name too long: %s' % name)
        self.name = name
        self.ext = ext
        self.data = bytes(data)
        self.start = start
        self.length = len(self.data) if length is None else length

    @property
    def sectors(self):
        return (len(self.data) + SECTOR - 1) // SECTOR


def build(files, label=' ' * 8, truncate=True):
    """Return the image bytes.

    truncate=True cuts the image right after the last used sector (this is how
    the original 2010 release image was stored); False gives a full 640K disk.
    """
    if len(files) > 128:
        raise ValueError('too many files')
    img = bytearray(TOTAL_SECTORS * SECTOR)
    pos = SECTORS_PER_TRACK            # first free logical sector
    for i, f in enumerate(files):
        track, sector = divmod(pos, SECTORS_PER_TRACK)
        entry = f.name.ljust(8).encode('latin1') + f.ext.encode('latin1')
        entry += struct.pack('<HHBBB', f.start & 0xFFFF, f.length & 0xFFFF, f.sectors, sector, track)
        img[i * 16:i * 16 + 16] = entry
        img[pos * SECTOR:pos * SECTOR + len(f.data)] = f.data
        pos += f.sectors
    if pos > TOTAL_SECTORS:
        raise ValueError('disk full: %d sectors needed' % pos)
    track, sector = divmod(pos, SECTORS_PER_TRACK)
    sys = 8 * SECTOR
    img[sys + 0xE1] = sector
    img[sys + 0xE2] = track
    img[sys + 0xE3] = DISK_TYPE_80DS
    img[sys + 0xE4] = len(files)
    struct.pack_into('<H', img, sys + 0xE5, TOTAL_SECTORS - pos)
    img[sys + 0xE7] = 0x10            # TR-DOS id
    img[sys + 0xF4] = 0               # deleted files
    img[sys + 0xF5:sys + 0xFD] = label.ljust(8)[:8].encode('latin1')
    if truncate:
        del img[pos * SECTOR:]
    return bytes(img)


def read(image):
    """List of (name, ext, start, length, data) for non-deleted files."""
    res = []
    for i in range(128):
        e = image[i * 16:i * 16 + 16]
        if len(e) < 16 or e[0] == 0:
            break
        if e[0] == 1:
            continue
        name = e[0:8].decode('latin1').rstrip()
        start, length, secs, sector, track = struct.unpack('<HHBBB', e[9:16])
        off = (track * SECTORS_PER_TRACK + sector) * SECTOR
        res.append((name, chr(e[8]), start, length, image[off:off + secs * SECTOR]))
    return res
