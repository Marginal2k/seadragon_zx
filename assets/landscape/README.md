# Landscape (level map)

Source: `Landscape.txt` (text, hand-editable). The build converts it with `tools/gfx.py` into
`build/gen/landscape/Landscape.bin` (tiles) and `build/gen/landscape/LandscapeAttr.bin` (attributes),
which `src/data/LandscapeData.asm` / `LandscapeAtrData.asm` include.
`python tools/gfx.py render-map` draws a PNG preview of the whole level (`build/map.png`, 1 px = 1 Spectrum
pixel; approximate: attribute colours + tile bitmaps at shift 0).

## Text format

```
tiles R: X:tile[/ff] X:tile ...
attr  R: X:aa X:aa ...
```

* `R` - znak row, 0..19, top to bottom (`NUMBER_OF_ZNAKOLINES` = 20). All 20 rows of both kinds must be present.
* `X` - column in znaks (8 px) from the start of the level, 0..1289 (`LANDSCAPE_LENGTH`), strictly ascending in a row.
* `tile` - `sNN` single tile NN (0..31, cell NN of `assets/tiles/single.png`, 16 px wide) or `dNN` double tile NN
  (0..20, `assets/tiles/double.png`, 24 px wide). Tile code in the binary: 32+NN / 64+NN.
* `/ff` - legacy filler byte in hex, optional (default 00). See below.
* `aa` - ZX attribute byte in hex: bit 6 bright, bits 5-3 paper, bits 2-0 ink. Bit 7 (flash) must be 0, the
  engine uses it as a "not yet visible" flag.
* `#` starts a comment.

An entry is an *event* that fires when the scrolling window reaches X: the tile is printed at the right edge, the
attribute is written into the cell column; afterwards they scroll with the picture. The map is therefore sparse:
the rock body is mostly coloured by attributes, tiles only add pixel-level shapes (slopes, edges). Tile s05 is the
solid block, s13 a solid/empty edge, etc. (`STRIP_TILE_*` constants in `src/Constants.asm`).
Every row ends with an entry at X = 1289 (sentinel; keep it unless you also change the level length).

Rules checked by the importer: first X < 256, every step to the next X is 1..255 (the binary stores only the low
byte of X and restores the high byte by counting wrap-arounds).

If you add or remove entries, update `ds 1349` in `src/world/LandscapeXCoordinates.asm` (and the attribute
counterpart): the assembler prints the needed value (`assert` in `LandscapeData.asm` / `LandscapeAtrData.asm`).
The level has 1348 tile entries and 1127 attribute entries.

## Binary format (build/gen)

`Landscape.bin`: 20 little-endian words (byte offsets of each row from the end of the word table), then records of 4
bytes `[filler0, filler1, tile code, X low]`, rows concatenated, each row sorted by X.
`LandscapeAttr.bin`: same table, records of 2 bytes `[attribute, X low]`.

At build time `LandscapeData.asm` (Lua) turns the offsets into absolute pointers, overwrites `filler0` with the low
byte of the tile print routine and the tile code with the low byte of the tile address. At game start the engine
overwrites `filler1` with the high byte of the print routine, so both filler bytes are dead data for the game.
`filler0` is always rewritten by the build (the importer writes 0); `filler1` is kept in the text as `/ff` only so
that the image stays byte-identical to the 2010 release. For new tiles just omit it.
