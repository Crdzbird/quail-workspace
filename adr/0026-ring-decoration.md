# ADR 0026: Ring decoration around the symbol

Status: Accepted (2026-11-21)

## Context

The owner shared round codes found under "circle QR design" (2026-11-21):
a Kik code, a WeChat mini program code, an Apple App Clip code, a
ring-shaped code from a university project, and the "circular QR codes" of
QR Code Chimp and Uniqode.

- The Kik, WeChat and App Clip codes are not QR codes. Their bits sit on
  rings around a logo and only their owners' apps read them; they look
  sparse because they carry a short ID, not a link. quail is a QR library
  (ISO/IEC 18004) and will not copy those formats.
- The ring-shaped university code: its format is unknown to us; not
  assessed.
- The "circular QR codes" of QR Code Chimp and Uniqode are ordinary square
  QR symbols inside a circle, with decoration around them. quail already
  draws these (ADR 0021, 0024).

The owner liked the look of the rings. A scanner reads only the square
symbol and ignores whatever surrounds it beyond the light margin, so the
decoration around the symbol can be drawn as rings of arcs instead of
modules while the code stays a QR code every scanner reads.

Today (read from the source on 2026-11-21):

- Decoration is a seeded half of the cells inside the outline and outside
  the protected square (`FillDecoration` in `geometry/builder.cpp`), drawn
  with the data's module style in layer `decoration`, or `decorationEdge`
  clipped to the outline under `SilhouetteFit.seamless`.
- The seed is `decoration_seed` mixed with a hash of the code's content.
- Path IR has quadratic and cubic verbs, so arcs need no format change.
- The round badge recipe (circle, seamless, white bars on dark grey,
  round logo) decodes in the gallery test but looks busy next to a Kik
  code: the square symbol of a link holds hundreds of modules, and the
  decoration repeats the same grid texture around it.

Geometry of a circle outline (arithmetic, not measured): under `symbol`
or `seamless` fit the circle passes through the corners of the symbol
plus one module, so for a version 3 code (29 modules, 31 with the ring)
the band between the square and the circle is about 6.4 modules wide at
the middle of each side and 0 at the corners. Full rings exist only
beyond the corners, so the outline has to grow; `outerPadding` does not
help, as it adds canvas outside the outline.

## Decision

### Ring pattern

- A new decoration pattern, `rings`, beside today's `modules` (default).
  Rings are circles centred on the symbol's centre, one module apart,
  from the first circle that clears the protected square out to the
  outline. Under `widest` placement (ADR 0025) the centre is the placed
  symbol's centre.
- Each ring is broken into dashes: arcs with round ends whose stroke width
  is the data style's `scale`. Dash and gap lengths are drawn from the
  same content seed as today's decoration, so a code always draws the same
  way and two payloads differ. A dash shorter than the stroke width is a
  dot.
- Arcs of a ring are kept only where they stay at least one module outside
  the symbol (the protected square); near the symbol they are cut, not
  bent. Every outline clips the rings (layer `decorationEdge`), so rings
  work in a heart or a figure as well as a circle.
- Under `rings` the outline is scaled to hold the symbol, its one-module
  light ring and `ringBand` full rings beyond the corners of that square
  (default 4, 0 to 32). With a band of 0 the outline fits as today and
  rings only fill the part of it outside the square.
- The symbol itself keeps the data's module shape (bars, dots, chains and
  so on); only the decoration changes.

### API and ABI

- C ABI 0.11: `decoration_pattern` (0 modules, 1 rings) and `ring_band`
  appended to `qr_geometry_options`; zero-initialised callers keep
  today's drawing.
- Dart: `QrStyle.decoration` (`DecorationPattern.modules`, `rings`) and
  `QrStyle.ringBand`.
- Arcs are built from cubic segments of at most 90 degrees with integer
  control points in the core, like every other shape, so goldens, SVG,
  PDF, the rasterizer, Flutter and the web share them.
- Palette colours (ADR 0025 part B) colour each dash like a decoration
  subpath.

### Scannability

- Rings never come closer than one module to the symbol, so the symbol
  keeps a light ring on every side, which ADR 0021 measured as readable
  for the `symbol` fit; the finder guard of ADR 0024 is then not needed.
- Before acceptance, ring codes join the seamless suite (every outline of
  the catalog, the figures of ADR 0025, three module styles, light and
  dark pages, four capture conditions) and the analyzer suite. Rings
  enter the safe envelope only if every measured code decodes; the rates
  go in `benchmarks/rings-0026.md`.

## Verification

- Goldens for rings in a circle, a heart and a figure; existing goldens
  unchanged.
- Decode rates as above; any wrong payload fails.
- Gallery: the round badge recipe redone with rings, next to the module
  version.

## Consequences

- Round codes that look close to the owner's examples while staying QR
  codes any camera opens.
- The middle is still a square block of modules; no QR code can avoid
  that. Rings only change what surrounds it.
- One more decoration path to keep in step across exports, Flutter and
  transitions (rings cross-fade like decoration does today).

## Owner decisions (2026-11-21)

- Clearance: one module of light around the whole symbol.
- Dashes: random-length dashes with round ends, short ones as dots.
- Outlines: rings clipped by any outline.
- Band: 4 full rings by default.

## Implementation notes (2026-11-21)

- Angles are integers in 1/65536 of a turn. Sine and cosine come from a
  quarter-wave table of 1025 Q30 values built at compile time, with
  linear interpolation between entries, so the core stays integer-only at
  run time and every platform gets the same points (largest error in the
  native test: under 2000 parts in 2^30).
- Each dash is one closed subpath: the outer arc, a round cap, the inner
  arc back and the other cap, every arc as cubics of at most a quarter
  turn. Dash lengths are 0 (a dot, 3 in 10) or 0.5 to 5 modules; gaps
  between cap tips are the dash width plus 0.25 to 1.25 modules.
- A dash is cut where its centre line leaves the outline or comes within
  half its width of the protected square, sampled every quarter module of
  arc; the protected square is the one the fit keeps free (the symbol and
  one module for `symbol` and `seamless`, the quiet zone for `quietZone`).
- The band grows the protected square by ceil(band / sqrt 2) modules on
  each side before the outline is fitted, so a circle holds at least
  `band` full rings beyond the square's corners.
- Rings go in path IR layer 8 (`decorationEdge`); no decoration modules
  and no finder guard are drawn with them. Path IR is unchanged.
- Measured in `benchmarks/rings-0026.md`: 1152 of 1152 images decode with
  zxing-cpp and the quail reader, 0 wrong payloads, so rings are inside
  the safe envelope.

