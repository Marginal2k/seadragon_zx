# Assets

Everything graphical is stored in editable form and converted to the binary data the game expects by
`tools/gfx.py` (pure Python, no packages needed). `python build.py` runs the conversion automatically
(`convert_assets()`, output in `build/gen/`, found by sjasmplus through `--inc=build/gen`); the result is
byte-identical to the original 2010 data (checked with `python build.py --verify` at the git tag `release-2010`).

| Kind | Source (edit this) | Generated binary (`build/gen/`) |
|---|---|---|
| Sprites (19) | `sprites/<Name>.png` + `sprites/sprites.json` | `sprites/<Name>.bin` |
| Tiles | `tiles/single.png`, `tiles/double.png` | `tiles/Tiles.bin` (4096 bytes) |
| Font | `fonts/main.png` | `fonts/main.fnt` (768 bytes) |
| Level map | `landscape/Landscape.txt` (see `landscape/README.md`) | `landscape/Landscape.bin`, `LandscapeAttr.bin` |
| Screens | `screens/*.scr` (standard 6912-byte ZX screens, edit with any ZX graphics tool) | packed by the build |
| Sound / music / demo | `gs/`, `sfx/`, `music/`, `demo/` | not covered by `gfx.py` |

## Commands

```
python tools/gfx.py import [sprites|tiles|font|landscape|all]   sources -> binaries   (--from assets --to build/gen)
python tools/gfx.py export [sprites|tiles|font|landscape|all]   binaries -> sources   (--from build/gen --to assets)
python tools/gfx.py check                                       round-trip every asset, prints problems
python tools/gfx.py render-map [out.png]                        whole-level preview (default build/map.png)
```

`export` is only needed to regenerate the sources from binaries (e.g. after changing a format, or when porting):
run `python build.py`, then `python tools/gfx.py export`. It overwrites the sources, including `sprites.json`.

## PNG conventions

* 1 image pixel = 1 Spectrum pixel. Do not scale. Do not resize sheets or move cells; the importer checks the size.
* Files are 8-bit indexed PNGs, but the importer works by colour (nearest palette colour), so any editor that keeps
  the colours (also RGB/RGBA output) is fine. Do not use anti-aliasing or other colours.
* Grey (128,128,128) is the grid / "not stored" colour. Grid lines (1 px between cells) are ignored.
* The game prints every data row of masked sprites and tiles on **two** screen lines (vertical doubling), so a
  16-line-high object is 8 rows in its PNG. Only the submarine, bubbles and missile use 1 row = 1 line.

### Sprites (`sprites/*.png`, `sprites.json`)

A sheet is a grid: one row per *variant*, one column per *frame*. `sprites.json` describes each sheet
(`kind`, `cols` = width in bytes, `rows`, `variants`, `frames` per variant, `order` in the binary file, `derived`).
The binary is `variants * frames` frames concatenated (`variant-major`: all frames of variant 0, then variant 1;
`shift-major`, used by the submarine: frame 0 of variant 0, frame 0 of variant 1, frame 1 of variant 0, ...).
Frame k is normally the sprite shifted right by k pixels (the engine selects the frame by `X & 7`).

**Frames that are exact 1-pixel-per-step shifts of frame 0 are not stored**: `"derived": true` means only the first
cell of that row is present (the rest is grey) and the importer regenerates frames 1..7. This was proved by regenerating
and comparing with the original bytes. Sprites with `"derived": false` (Gun, Laser, Cruiser, Explosion, Launcher, Beam,
Bullet, Bubble, Missile) have hand-drawn frames (animation phases, or shifts with redrawn edges); all frames are stored
and must be edited.

Kinds:

* `masked` (3 bytes x 8 rows = 24x8 "double" sprites; 2 x 4 = 16x4 "single" sprites): mask + sprite per byte.
  The game does `screen = (screen AND mask) OR sprite`. Colours: magenta = transparent (mask 1, sprite 0), black = opaque
  paper (0, 0), white = opaque ink (0, 1), yellow = mask 1 + sprite 1 (ink over background; not used in the original,
  exists only so any byte pair can be represented). Rows are stored zig-zag ("snake"): even rows left to right, odd rows
  right to left; every cell is 2 bytes `[mask, sprite]`. The middle byte of 3-byte sprites is drawn without mask (always
  opaque); its mask byte is stored but ignored by the game.
* `mono` (Bubble, Missile: 16x5): 1 bit, XOR-printed, black/white only, snake order, 1 byte per cell.
  Bubble has 8 animation frames, Missile 4 (directions).
* `submarine` (40x11; 2 variants = propeller phases, x 8 shifts): 1 bit. Rows 0-4 (the tower) store only bytes 2-3, rows
  5-10 all five bytes; the unstored area is grey and must stay grey.

Frame sizes in the binary: double sprite 48 bytes, single 16, bubble/missile 10, submarine 40.

| File | Frames in binary | Stored in the PNG |
|---|---|---|
| Rock | 16 = 2 x 8 (stalactite, falling rock) | 2 (one per variant) |
| Gun, Laser | 16 = 2 x 8 | 16 |
| Shield, Reactor, MineF, MineH | 8 | 1 |
| Board, Bomb, SEmpty (16x4) | 8 | 1 |
| CruiserL, CruiserR, Explosion, Launcher | 8 | 8 |
| Beam, Bullet (16x4) | 8 | 8 |
| Bubble 8, Missile 4 | 8, 4 | all |
| Submarine | 16 = 8 shifts x 2 variants | 2 |

### Tiles (`tiles/single.png`, `tiles/double.png`)

`single.png`: 32 tiles, 16x4 px each (8 per sheet row); `double.png`: 21 tiles, 24x4 px (7 per row). The tile name used
in the level map is `sNN` / `dNN`, NN = position counting left to right, top to bottom. Each cell is one red
*context column* followed by the tile. Tiles are printed overwriting (no mask), each row on two lines. The binary
holds 8 pre-shifted copies of every tile (16 banks of 256 bytes: singles in banks 0-7, doubles in banks 8-15; shift k in
bank k; tile bytes are znak-major: 4 bytes per 8-px column). The 7 shifted copies are derived from the PNG: shifted
right k pixels, the pixels entering on the left are the context column (dark red = 0, light red = 1, one per row),
pixels pushed out on the right are dropped. For ordinary tiles the context equals the tile's first column; for slope
tiles it continues the slope. This reproduces the original data exactly for all 53 tiles.

### Font (`fonts/main.png`)

96 glyphs of 8x8 (characters 32..127) in a 16x6 grid, white = set bit. The binary is 768 bytes, 8 bytes per glyph, top
row first, bit 7 = left. In-game text uses the first 512 bytes (characters 32..95, `src/gfx/Font.asm`); the finale
(`src/core/Finale.asm`) uses all 768 bytes.

### Level map

See `landscape/README.md`.
