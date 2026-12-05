# ADR 0029: Pattern styles (spiroglyphic and related line art)

Status: Accepted (2026-12-04)

## Context

The owner asked whether a QR code can be drawn in the spiroglyphic style
(one spiral line whose weight carries the picture), and listed related
styles: spirograph and guilloche rosettes, mandalas, continuous line art,
halftone dots and dot waves, moire and op art, and contour maps
(2026-12-04). The aim is a library whose squares (modules and finder
patterns) can carry these patterns, not only plain shapes. The owner chose
vector geometry in the core over a Flutter-only shader.

A prototype (Dart, raster only, not in the repository) drew a code under a
line or dot screen: at each point the screen gives the distance to its
nearest line or dot centre, and the point is ink when that distance is
under a coverage taken from the module there (light modules a hairline,
dark modules wide or solid, eased in the last 0.15 module before a module
edge). Codes at versions 2, 5 and 10, 4 to 12 pixels per module, clean and
box-blurred, read by zxing-cpp and the quail reader without the second
chance. Line pitch 1/3 module (dots 1/2), light coverage 0.12; quail reader
results out of 18 (zxing-cpp equal or up to 4 lower):

| Style | Pattern in light areas only | Finders patterned in their light rings | Pattern inside dark modules too (0.9) |
|---|---|---|---|
| Spiral | 17 | 17 | 14 |
| Concentric | 17 | 17 | 15 |
| Wave lines | 18 | 15 | 13 |
| Guilloche rosette | 17 | 17 | 14 |
| Mandala | 17 | 17 | 14 |
| Halftone dots | 18 | 18 | 18 |
| Op art | 17 | 16 | 13 |
| Topography | 16 | 17 | 0 |

Earlier spiral runs: a pitch of one module never decoded; blending module
darkness smoothly between centres (the classic spiroglyph look) read 10 of
18, sharp module edges 16 of 18. Failures were clean sharp images, where
white gaps between lines inside a dark module read as stripes; every
blurred image decoded.

Today (read from the source on 2026-12-04):

- The builder turns module masks (data, timing, decoration, decoration
  edge) into paths per module shape; chains already overlap and fill with
  the non-zero rule (ADR 0025). Ring decoration builds arcs with the
  integer fixed-point sine table (ADR 0026, 0028).
- Logo modules are left out of the data mask (`hidden`).
- C ABI 0.13. Path IR, SVG, PDF, the rasterizer and Flutter draw any layer
  path; the analyzer rasterizes the geometry it judges.

## Decision

### One pattern over the modules

- `QrStyle.pattern` (`QrPattern`): a style, a pitch in modules, a light and
  a dark coverage (shares of the pitch; 1 or more makes dark modules
  solid) and how finders are drawn. Without a pattern nothing changes.
- The pattern replaces the module shapes of the data, timing-as-data and
  decoration masks: each line of the style becomes one ribbon whose width
  follows the module under it (light coverage over light modules, dark
  coverage over dark ones, eased in the last 0.15 module before an edge),
  so a code is a few long ribbons instead of hundreds of squares. Halftone
  dots become one circle per dot, its area following the module.
- Ribbons of neighbouring lines touch or overlap over dark modules, so
  pattern layers fill with the non-zero rule, every ribbon wound the same
  way, as chains are.
- Hidden (logo) modules and the area the fit keeps free get no ribbon, not
  even a hairline.

### Styles

- Spiral (one Archimedean spiral from the centre), concentric circles,
  wave lines, guilloche rosette (circles modulated by two sine terms;
  spirograph-like curves), mandala (circles modulated by a petal count),
  op art (warped parallel lines) and halftone dots on a 45 degree grid.
  Each line is a parametric curve walked by the core, so no style needs a
  contour tracer.
- Topography (contours of a height field) is left out of this ADR: it
  needs contour tracing, and the prototype could not pattern dark modules
  with it. Continuous line art is the spiral.

### Finders

- `solid` (default): finder patterns keep today's eye shapes and the
  pattern skips them.
- `patterned`: the eye shapes stay solid in their dark rings and the
  pattern's hairlines run through their light rings and separators, so the
  corners carry the pattern too.

### Geometry and determinism

- Curves are walked in integer units with the fixed-point sine table of
  ADR 0026; points every quarter module, plus one at each module edge and
  ease boundary, so a ribbon's width changes exactly where the modules
  change. Same options, same path IR on every platform; goldens cover each
  style.
- Every outline and fit works: the pattern runs over the decoration
  around the code too, clipped to the outline like the rings.
- Path size: a version 10 code at pitch 1/3 is about 10,000 modules of
  line. Pitches under 1/4 module are refused, and IR and SVG sizes are
  measured and recorded; if they are too large, a ribbon side is written
  as cubic segments instead of points.

### API and ABI

- C ABI 0.14: `pattern_style` (0 none, 1 spiral, 2 concentric, 3 wave
  lines, 4 rosette, 5 mandala, 6 op art, 7 halftone dots),
  `pattern_pitch` (units, 256 to 1024), `pattern_light` and
  `pattern_dark` (thousandths of the pitch, 0 to 1200) and
  `pattern_finders` (0 solid, 1 patterned) appended to
  `qr_geometry_options`.
- Dart: `QrPattern` and `QrPatternStyle` in `quail`; nothing new in
  `quail_flutter`, which paints the layers it gets.

### Scannability

- The full read-back suite (every outline, module scales, light and dark
  pages, clean, blur, noise and perspective, both readers) runs for every
  style, pitch 1/4 to 1/2, finders solid and patterned, and dark coverage
  0.8, 0.9 and 1.05. Results go in `benchmarks/patterns-0029.md`; any
  wrong payload fails.
- A style, pitch and coverage enter the safe envelope only where every
  measured code decodes. From the prototype the expected envelope is
  dark coverage of 1 or more for line styles (pattern in light areas) and
  any coverage for halftone dots; patterned finders as measured.
- The analyzer judges pattern codes as drawn, like any other geometry.

## Verification

- Native tests per style: determinism, coverage over light and dark
  modules, nothing inside hidden modules, everything inside the outline
  and the canvas, finder modes.
- Goldens for each style; existing goldens unchanged.
- Dart parity of the goldens, Flutter paint-and-decode tests, browser
  tests on both web compilers.
- Build time and path IR and SVG sizes recorded for versions 2, 10 and 25.

## Consequences

- Line art styles for every code, in every export and on every platform,
  judged by the same analyzer and envelope as the rest.
- Larger geometry than module shapes: more points to build, store and
  paint. Measured before the envelope is set.
- Patterns inside dark modules stay outside the envelope for line styles
  unless the full suite says otherwise; the classic smooth spiroglyph
  look is one of those.

## Owner decisions (2026-12-04)

- Approved, built in the core as vector geometry.
- Styles: all seven (topography later).
- Finders: solid by default; patterned is an option.
- Random looks: the scannable mode may pick patterns that are inside the
  envelope.
- Dark-module patterns: offered, outside the envelope unless measured
  safe, so the analyzer and debug warnings report them; random looks
  never pick them.

## Implementation notes (2026-12-04)

- Each line is sampled every eighth of a module. A ribbon side point is
  dropped when the side stays within 6 units (6/1024 module) of a straight
  segment over at most 16 samples; at version 10 and a pitch of 1/3 this
  took the line styles from 0.88 to 1.29 MB of path IR to 0.51 to 0.78 MB
  (0.65 to 1.01 MB at the default pitch of 1/4). Halftone dots under 1/16
  module of radius are drawn as squares of the same area (4 points instead
  of 13).
- No extra points are added at module edges and ease boundaries, as the
  Decision planned: the width eases across the 0.3 module around each edge
  (0.15 on either side, half way at the edge), more than two samples, so
  the eighth-module samples already follow each change. Goldens cover
  every style.
- The rosette's two sine terms fade in over the first 3 modules of radius;
  without the fade the centre was a knot of crossing lines.
- Measured envelope (`benchmarks/patterns-0029.md`): line styles at a
  pitch of 1/4 module with dark coverage 1.05 and solid finders read as
  well as plain square modules on the same images (71 or 72 of 72 against
  71 for the plain code, zxing-cpp). Wider pitches lost reads under noise,
  and patterned finders for line styles read 64 to 70 of 72 with
  zxing-cpp, so both stay outside. Halftone dots with dark coverage 0.9 or
  more stay inside up to a pitch of 1/2 with solid finders and 1/3 with
  patterned ones.
- The default pitch is 1/4 module, so `QrPattern(style: ...)` is inside
  the envelope for every style.
- Halftone dots at the default pitch are large: 3.6 MB of path IR at
  version 10 and 15.6 MB at version 25 (1.0 and 4.3 MB at a pitch of 1/2).
- The first full sweep hung zxing-cpp v3.1.1 on one blurred mandala image:
  the detector paired two finder patterns at the same point and
  `TraceLine` never returned on arm64. The quail reader runs the same
  code, so the vendored zxing-cpp now carries a two-guard patch
  (`third_party/zxing-cpp/patches/`), checked by
  `tool/check_zxing_vendor.sh` and covered by a native test.
- A ribbon side or dot reaching past the edge of its cell into a cell the
  pattern leaves free (the quiet zone, the guard of a seamless fit, logo
  modules, solid finders) is cut at that edge. Before, sides spilled up to
  about 0.13 module, which the analyzer saw as ink in the quiet zone (a
  seamless margin of 0.88 module instead of 1). A native test checks the
  quiet zone of every style stays blank.
