# ADR 0091: Tiling patterns

Status: Accepted (2026-12-26)

## Context

Feature 58 of the roadmap to 1.0, final round: fabric, wrapping paper
and wallpaper printed with codes, where any piece cut from the roll, at
any angle, still carries a code that reads. That needs a pattern that
repeats without a seam, tiles that keep their quiet zones, and a
measured answer to how large a piece must be.

## Decision

- `tilePattern(payloads)` gives a `QrTilePattern`: one code per payload,
  all at one error correction level (`EccLevel.medium` by default) and
  at the smallest version that holds the longest, so every tile is the
  same size. A tile is the code, a light quiet zone (2 modules by
  default) and half of a decorated band (`gap`, 4 modules by default)
  on each side, so neighbouring tiles share a band. Columns of tiles
  take the codes in turn; the same payload in every tile is one payload.
- `QrTiling.square` lines rows up; `QrTiling.brick` moves every other row
  half a tile across. The pattern repeats after `periodWidth` (a tile
  per code) and `periodHeight` (one tile, or two for brick).
- The band's decoration, in a grey of brightness `decor` (150 of 255 by
  default): a right triangle in each tile corner with legs 0.45 of the
  gap, so four corners meeting on a square grid make a diamond, and dots
  a quarter of the gap across, two modules apart, along the middle of
  each side's band. Each tile's decoration stays inside the tile, so
  the pattern stays exact when rows shift.
- `shade(x, y)` gives the brightness at any point of the endless
  pattern, in modules. `tileRaster` samples it into a `QrRaster` at any
  scale, offset and angle, which draws a print or any crop of one.
  `tileSvg` writes an SVG whose `<pattern>` element holds one repeat
  (tiles around its edges included, clipped by the pattern), filling a
  rectangle of a chosen number of repeats; units are modules.

## Verification

Measured on this Mac on 2026-12-26 (VM), with three payloads
`https://example.com/tile/1` to `3` (version 2, tiles of 33 modules)
or the first alone:

- The pattern has no seam: at 2000 random points, shifting by a period
  across or down gives the same shade, for both tilings.
- One repeat of three tiles, drawn at 3 pixels a module, reads all three
  payloads; the SVG's pattern is 99 modules wide and holds the expected
  number of tiles and dots.
- Crops: square crops of a given side in modules, drawn at 3 pixels a
  module at a random offset in the period and a random angle from 0 to
  360 degrees, read with the default live pipeline
  (`QrReadPipeline.balanced`). A crop counts when at least one code in
  it reads as one of the payloads. 40 crops per size:

  | Crop side (tiles) | 1.25 | 1.5 | 1.75 | 2.0 | 2.25 | 2.5 | 2.75 | 3.0 |
  |---|---|---|---|---|---|---|---|---|
  | Square, 1 payload | 3 | 12 | 27 | 37 | 40 | 40 | 40 | 40 |
  | Square, 3 payloads | 4 | 13 | 29 | 39 | 39 | 40 | 40 | 40 |
  | Brick, 1 payload | 6 | 16 | 29 | 40 | 40 | 40 | 40 | 40 |
  | Brick, 3 payloads | 5 | 16 | 33 | 36 | 40 | 40 | 40 | 40 |

  A second run of 200 crops each, with other random draws: at 2.25
  tiles square crops read 198 and 197 of 200 and brick crops 200 and
  200; at 2.5 tiles all four read 200 of 200.
- The stated crop size is therefore 2.5 tiles across: 83 modules for
  these tiles, 249 pixels at 3 pixels a module. The tests read 25 random
  crops of that size for each of the four cases, on the VM and in Chrome
  with dart2js and dart2wasm.

## Consequences

- The crop size is measured, not proven: random crops can miss a worst
  case, and it was measured for version 2 tiles with the default quiet
  zone and gap. It scales with the tile; other settings need their own
  measurement.
- Crops are drawn sharp, flat and evenly lit. Fabric stretches, folds
  and shows its weave; a printed roll should be tested as printed.
- The decoration is a light grey that the reader took for background in
  these tests; darker or busier decoration was not tried and could stop
  finders being found.
- Different payloads change only along a row; tiles in one column carry
  the same code.
