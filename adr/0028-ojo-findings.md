# ADR 0028: Findings from ojo

Status: Accepted (2026-12-27; proposed 2026-11-24, shipped in 0.0.10 to 0.1.0, confirmed for 1.0 by ADR 0032)

## Context

The ojo security app draws its pairing QR codes as random quail looks
(ADR 0027): version 4 at level H with ojo's logo, outlines square, rounded
square and squircle 4 and 6, read back from 320 x 240 camera frames. Its
sessions reported five problems (ojo hand-over notes of 2026-11-21 and
2026-11-23):

1. Ring dashes reach about half a stroke past the outline (seeds 97, 776,
   1068 of `ojo://pair?code=OJO-7Q4K-29XM`: up to 511 units), and past
   the canvas when the outline touches it. ADR 0026 says every outline
   clips the rings.
2. The SVG export has no gradients, so a linear gradient look is written
   in its first colour (ADR 0027, Consequences).
3. Random looks keep `outerPadding` 0, so every outline but the square
   touches the canvas on all four sides.
4. `flutter build` warns on every build that `shaders/quail_modules.frag`
   uses a texture sampler alongside several `return` statements in
   `main`, which may fail to compile on Windows (flutter/flutter#190809).
5. In the scannable mode a seed that fails re-rolls to seed + 1, so seeds
   s and s + 1 often give the same look (seeds 2 and 3 in the test below).

Read from the source on 2026-11-24:

- `AddCut` in `geometry/rings.cpp` keeps a dash while its centre line is
  inside the outline; the round end and half the stroke then cross it.
- `InPolygon` in `geometry/silhouette.cpp` compares two products of
  64-bit values. The ring builder asks with the canvas in units (1024 a
  module), and from about 45 modules the products overflow, so polygon
  outlines (hexagon, octagon, star) take points more than a module
  outside them. The builder's other callers pass cells, where the
  products stay small.
- Renderers already clip layer role 8 to the outline (Flutter, SVG, PDF,
  rasterizer), so the spill shows only where the canvas edge cuts it or
  where a caller draws the path IR without clipping.

## Decision

### Rings stay inside the outline

- A dash may cover a point of its ring only when a circle of points around
  it, of radius half the stroke plus 2 percent and 32 units, lies inside
  the outline (16 points; their polygon holds the stroke's disc) and, for
  polygon outlines, no outline vertex lies within that radius, so concave
  corners cannot reach in between the points.
- A sample whose exact distance to every edge of a polygon outline is at
  least that radius plus 4 units skips the circle: rounding moves the
  vertices and the circle's points by under 2.5 units together, so both
  tests would pass anyway and the dashes are the same.
- `InPolygon` compares the products exactly in 128 bits (two 64-bit
  words), so the test holds on any canvas. Every result that did not
  overflow before is the same.

### Gradients in the SVG export (C ABI 0.13)

- `qr_export_options` gains `gradient_roles`, `gradient_angle` (1/65536 of
  a turn), `gradient_colors`, `gradient_stops` (0 to 65536) and
  `gradient_length` (0, or 2 to 16). Zero-initialised callers get the
  exports of 0.12.
- The gradient runs through the centre of the canvas from the centre
  minus (width / 2 cos, height / 2 sin) to the centre plus them, which is
  where quail_flutter's `LinearGradientBrush` with begin
  `Alignment(-cos, -sin)` and end `Alignment(cos, sin)` puts it.
- The SVG writes one `<linearGradient gradientUnits="userSpaceOnUse">`
  in `<defs>`, with an id hashed from its own text so codes can share a
  page, and fills the chosen layers with it. The PDF fills them with the
  first colour, as before; PDF shadings are left for later.
- Dart: `QrLinearGradient(colors, stops, angle)` in degrees and
  `QrExportOptions.gradient`, which fills every layer missing from
  `fills`, in place of `foreground`. `QrRandomLook.exportOptions()`
  (extension `QrRandomLookExport`) maps a look's colours to export
  options; the browser extension's SVG download uses it. A gradient whose
  `stops` do not match its colours one to one throws an `ArgumentError`
  before the core is called, which reads one stop per colour.

### Outer padding of random looks

- `QrRandomOptions.outerPadding` (0 to 16; other values throw an
  `ArgumentError` when a look is made). Null gives 2 modules to every
  look with an outline and 0 to a square one, whose quiet zone is already
  inside its canvas. ojo already pads its looks by 2.
- The padding is not drawn from the generator, so every other part of a
  look is unchanged: seed 42 with `outerPadding: 0` gives the same path IR
  as before.

### Re-roll seeds

- `QrRandomizer.retrySeed(seed, attempt)`: attempt 0 is the seed itself;
  attempt i is `(seed mod 2^32 + i * 0x9E3779B1) mod 2^32`. A look that
  re-rolls no longer lands on the first try of a neighbouring seed. A
  look's `seed` still gives the same look again, as its first try.
- Seeds that are good at their first try give the same look as before.

### One return per shader function

- `quail_modules.frag`: every function returns once and `main` writes
  `fragColor` once, with the state texture sampled before any branch at a
  clamped cell. The output is the same (motion goldens unchanged), and
  impellerc no longer prints the warning.

## Verification (2026-11-24, Apple M3 Max)

- Native: `Rings.DashesStayInsideTheOutlineAndTheCanvas` flattens the
  ring layer of 10 outlines, 3 fits, bands 0, 3 and 8 and dash widths 1.0
  and 0.6 and finds every point inside the drawn outline (within 2 units)
  and the canvas; before the change
  171 of 180 cases failed by up to 511 units.
  `Silhouette.PolygonTestHoldsOnLargeCanvases` failed before the change.
- Goldens: only `rings-heart` and `rings-rabbit` change; every other
  geometry, SVG, PDF and raster hash is the same.
- Rings scannability (`native_test/tools/rings_eval`, as in ADR 0026):
  1152 of 1152 images decode with zxing-cpp and the quail reader, 0 wrong
  payloads; every table in `benchmarks/rings-0026.md` is unchanged.
- Random looks (`dart run tool/random_eval.dart`, as in ADR 0027):
  scannable 1000 of 1000 inside the envelope with an ok verdict, all read
  back, 0 wrong payloads, at most 6 re-rolls; anything 804 of 1000 read
  back (805 before), 0 wrong payloads.
- Dart: neighbouring seeds 0 to 63 with ojo's options and a logo give 63
  different neighbour pairs (seeds 2 and 3 were equal before); padding,
  canvas bounds, gradient export and layout tests.
- Shader: `test/motion/shader_source_test.dart`; impellerc on the old file
  prints the warning, on the new file nothing.
- Ring build time (Dart VM, mean of 5 builds, rings with band 6 and bars
  at 0.6): circle 1.3 ms before ADR 0028 and 1.2 ms after, heart 2.0 ms
  and 3.5 ms, a 256-point custom outline 5.9 ms and 8.2 ms. Without the
  edge-distance shortcut the heart took 12.3 ms and the 256-point outline
  22.7 ms; the shortcut leaves every golden hash as it was.

## Consequences

- Ring codes are a little sparser at the outline: dashes end a stroke's
  half width earlier.
- Random looks are 4 modules wider with an outline; callers who want the
  old canvas pass `outerPadding: 0`.
- Callers of the C ABI who check `qr_abi_version` see 0.13; the export
  struct is 32 bytes larger on 64-bit targets and 20 on wasm32.
- PDF exports still draw a gradient look in its first colour.

## Owner decisions

Pending.
