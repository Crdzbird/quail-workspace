# ADR 0050: Custom shapes

Status: Accepted (2026-12-26)

## Context

Feature 17 of the roadmap to 1.0: brands want their own glyph as the
module shape, a heart, a hexagon, a logo mark, not only quail's built-in
shapes, and need to know whether a code made of it will scan.

## Decision

- `QrGlyph` is closed polygons in the unit cell, filled by the even-odd
  rule, with `QrGlyph.regular` and `QrGlyph.star` to start from and
  `glyphFromPath` in quail_flutter to flatten any Flutter `Path` drawn in
  the unit square.
- `QrGlyph.check()` applies the reasons the safe envelope keeps for data
  modules: at least half the cell inked (a circle at the envelope's 0.8
  scale covers 0.50), the middle third of the cell at least 98% filled,
  because scanners sample module centres, and no point outside the cell,
  where it could darken a light neighbour.
- `glyphPolygons(code, module, ball:)` lays a code out with the glyph for
  every dark data, timing, format and version module and for the finder
  balls. Finder frames and alignment patterns stay square: the envelope
  keeps finder frames to built-in shapes, and ADR 0030 showed how fragile
  they are.
- `glyphSvg` writes that layout as SVG, one unit per module, and
  `QuailGlyphCode` draws it in Flutter with quail's brushes.

## Verification

Hexagon, five point star and four point star glyphs pass the check, and
their codes, with star, octagon and hexagon balls, read back in the
widget tests; a 0.3 radius dot fails it as too thin.

## Consequences

- Glyph codes are drawn in Dart, not by the C++ core, so they do not take
  part in silhouettes, patterns, motion or the logo solver.
- Passing the check is not a promise like the envelope's measured bounds;
  the scan simulator (ADR 0048) and a phone confirm a design.
