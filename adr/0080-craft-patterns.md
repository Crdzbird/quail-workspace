# ADR 0080: Craft patterns

Status: Accepted (2026-12-26)

## Context

Feature 47 of the roadmap to 1.0, final round: people build codes from
toy bricks, stitch them on fabric and place them block by block in
games. They need a plan to follow and a parts list to buy from, and they
want to know before they start that the finished piece will scan. The
maker exports of ADR 0057 cover cutters and printers; this covers hands.

## Decision

- All three plans work on the code's modules plus a light border
  (`quietZone`), one cell per module, black on white.
- Bricks: `brickPlan(code)` gives a `QrBrickPlan` of `QrBrickPart`s on a
  square baseplate, one stud per module (border of 2 by default). Going
  row by row, each stud no plate covers yet gets the largest plate of
  `brickPlates` that fits over uncovered studs of its colour, lying
  across before standing down; a 1x1 always fits. `brickPlates` is
  quail's choice of the common plates one and two studs wide: 2x8, 2x6,
  2x4, 1x8, 2x3, 1x6, 2x2, 1x4, 1x3, 1x2, 1x1; callers can pass their
  own. `partsList` counts plates by colour and size, `brickCsv` writes
  it with a baseplate line, and `brickSvg` draws the plan from above in
  millimetres at 8 mm a stud with studs 4.8 mm across.
- Cross-stitch: `stitchChart(code)` gives a `QrStitchChart` with a full
  cross stitch in black on each dark cell and bare fabric elsewhere
  (border of 4 by default, it costs no thread). It reports the stitch
  count, the finished size for the fabric count (14 by default, cells of
  25.4 / count mm), the floss length and skeins. Floss is estimated per
  stitch as two diagonals on the front and two cell sides on the back,
  with nothing added for ends or waste, and skeins as 8 m of 6 strands
  split into the chosen number of strands (2 by default). `stitchSvg`
  draws a chart, one unit a cell, with every tenth grid line bold, an X
  in each cell to stitch and a key.
- Blocks: `blockCsv(code)` writes one row of block names per line and
  `blockJson(code)` writes `width`, `height`, a two-name `palette` and
  `rows` of palette indices. The names default to `black` and `white`;
  callers pass their game's block ids.
- Each plan has a preview of how it looks built, as a `QrRaster` seen
  from above: `brickPreview` (plates with grey gaps where they meet,
  round studs with a shadowed rim and a highlight), `stitchPreview`
  (light fabric with holes at cell corners, X stitches whose legs run
  corner to corner and are half a cell wide, fabric showing between
  them) and `blockPreview` (bevelled blocks with a four by four grain).
  The previews are what the tests read back.

## Verification

Measured by the tests on 2026-12-26 for `https://example.com/craft`
(version 2, 25 modules, 338 dark):

- The brick plan has 274 plates on a 29 by 29 baseplate (841 studs),
  232 mm square. Every stud is covered exactly once by a plate of its
  colour, every plate is in `brickPlates`, and the SVG has one rectangle
  per plate and 841 studs. The largest black plate is one 1x8; 45 black
  and 51 white plates are 1x1.
- The stitch chart is 33 cells square, 338 stitches, 59.87 mm at 14
  count, 2.96 m of floss, one skein; on 11 count it grows to 33 / 11
  inches. The SVG has one X per stitch.
- The block CSV and JSON give back every cell of the code.
- Read back with quail's reader, `QrReadPipeline.styled` (the live
  pipeline for styled codes) reads all three previews of this code and of
  a 62-character URL (version 4) at 6, 10 and 16 pixels a cell. A run at
  4, 6, 8, 12 and 16 pixels also read all of them. These pass on the VM
  and in Chrome with dart2js and dart2wasm.
- `QrReadPipeline.balanced`, the default live pipeline, is weaker on
  these textures: the stitches read at 4 and 6 pixels a cell but not at
  8 or more (light fabric shows between the legs along the module centre
  lines, where the finder check looks), and the bricks and blocks of the
  version 2 code failed at 16 pixels while reading at 4 to 12. The tests
  pin the stitch result at 6 and 12 pixels.

## Consequences

- The plans are black and white only, and the brick plan is greedy, not
  the fewest plates possible. Plates are not staggered to lock the
  mosaic together; it relies on the baseplate.
- The preview models are quail's own; no piece was built, stitched or
  photographed. Real thread, plastic sheen and light differ. A close,
  sharp photo of the stitches may need a reader as tolerant as the
  styled pipeline; from farther away it reads like a print.
- The floss estimate leaves out thread ends, travel between areas and
  waste, so buy more than it says. Skein length is the common 8 m of
  stranded cotton; other threads differ.
- Brick sizes are in studs; 8 mm a stud is the usual toy brick pitch and
  is only used for the finished size and the SVG.
