# ADR 0030: Finder eye shapes beyond squares and circles

Status: Accepted (2026-12-04)

## Context

The owner asked whether the large squares in three corners (the finder
patterns, drawn as a frame and a ball) can take more interesting shapes
than the traditional ones (2026-12-04), and asked for a prototype.

Today (read from the source on 2026-12-04):

- `EyeShape` has square, rounded (per-corner radii, mirrored for the other
  finders by default), circle, diamond (balls only) and as data. C ABI
  0.14 `qr_eye_style` carries the shape, four radii and the mirror flag.
- `geometry/eyes.cpp` draws a frame as an outer and an inner rounded
  rectangle (inner radius one module less) or two circles, and a ball as
  a rounded rectangle, circle or diamond.
- The safe envelope allows square frames, rounded frames with every
  corner radius up to 1.5 modules, and square, rounded or circle balls
  (`benchmarks/analyzer-m9.md`: radii of 2 modules and more failed in 48 of
  821 cases; circle frames failed often).
- The analyzer's finder check measures the 1:1:3:1:1 runs through the
  centre along both axes and both diagonals. A square frame with a circle
  ball is inside the envelope but gets a warning, because the diagonals of
  a circle ball leave a wide light ring (recorded in the M9 benchmark as
  intended).

### Prototype

A C++ tool (scratch only, not in the repository) drew codes with plain
square data modules on a white page, anti-aliased with 16 samples per
pixel, and replaced the three finders by shapes given as functions of the
module coordinates around the finder centre (frame: outer half size 3.5
modules minus inner 2.5; ball: half size 1.5). Payloads and levels rotated
through the corpus payloads at M, Q and H. zxing-cpp and the quail reader
read every image; no read returned a wrong payload.

Round 1: minimum versions 1 and 7, 3, 4, 6 and 8 pixels per module, clean,
box blur 1, noise 60 and perspective: 96 images per look.

| Frame / ball | zxing-cpp (of 96) | Perspective (of 24) |
|---|---|---|
| square / square (today) | 92 | 24 |
| rounded 1.5 / circle (today) | 96 | 24 |
| circle / circle (today, outside the envelope) | 74 | 4 |
| squircle / squircle | 95 | 24 |
| squircle / flower | 93 | 21 |
| leaf / leaf | 96 | 24 |
| octagon / octagon | 75 | 7 |
| engraved square / square | 65 | 16 |
| square / flower | 88 | 16 |
| rounded 1.5 / flower | 90 | 18 |
| square / star | 11 | 5 |
| star / star | 1 | 1 |
| heart / heart | 31 | 0 |
| dotted / circle | 92 | 24 |

Round 2, for the candidates: minimum versions 1, 4, 7 and 10, the same pixel
sizes, and a second, gentler tilt added to the four conditions: 240 images
per look.

| Frame / ball | zxing-cpp | quail + second chance | Perspective (of 48) |
|---|---|---|---|
| square / square (today) | 233 | 240 | 48 |
| rounded 1.5 / circle (today) | 238 | 240 | 48 |
| squircle / squircle | 239 | 240 | 48 |
| rounder squircle (exponent 3) / circle | 230 | 234 | 42 |
| squircle / full flower | 240 | 240 | 48 |
| leaf 2.5 / leaf | 238 | 240 | 48 |
| leaf 3.5 / leaf | 93 | 190 | 6 |
| square / full flower | 238 | 240 | 48 |
| square / four petals | 233 | 238 | 46 |
| dotted / circle | 233 | 240 | 48 |

The shapes, in module units around the finder centre:

- Squircle: |x/h|^4 + |y/h|^4 <= 1 (h 3.5 and 2.5 for the frame, 1.5
  for the ball). The library draws exponent 6 instead (notes of
  2026-12-05).
- Leaf: rounded on the two corners on the diagonal through the code's
  centre, sharp on the other two. Outer radius 2.5, inner 1.5, ball 1.
  This is today's rounded eye with radii on the top-left and bottom-right
  corners and the mirror flag on; only the envelope keeps it at 1.5.
- Full flower (ball): radius h (0.93 + 0.07 cos 8t), eight shallow lobes.
  A deeper flower (0.86 + 0.14 cos 8t) read 88 to 93 of 96.
- Four petals (ball): radius h (0.9 + 0.1 cos 4t).
- Dotted frame: the 24 ring modules drawn as round dots of radius 0.5
  module.

What the numbers say: shapes that keep most of the square's reach into its
corners read like a square; the rounder a frame, the worse it does under
perspective (the circle frame read 4 of 24 tilted images); a ball can be
decorative while it fills about the whole 3 by 3 area, and thin shapes
(stars, hearts) break detection.

Limits of the prototype: raster images only, plain square data modules, a
light page, versions up to 10, one reader setting.

## Decision

### New shapes

- `EyeShape.squircle`: frames and balls, exponent 6 (fixed; exponent 3
  was weaker under perspective, and exponent 4, built first, lost clean
  reads with thin modules; see the notes of 2026-12-05).
- `EyeShape.flower`: balls only, the full flower above.
- `EyeShape.petals`: balls only, four petals.
- `EyeShape.dotted`: frames only, one round dot of radius 0.5 module per
  ring module.
- The leaf needs no new shape: `CornerRadii.leaf(radius)` sets the
  top-left and bottom-right radii, and with the mirror flag every finder
  points its rounded corners along the diagonal to the centre.
- Alignment frames and balls take the same shapes and rules (balls only,
  frames only) as finders.
- Not built: octagon, engraved square, star, heart, the deeper flower and
  rounder squircles; each read clearly worse than today's square.

### Geometry and determinism

- Every outline is walked in integer units with the fixed-point sine
  table of ADR 0026: the squircle as x = h sign(cos t) |cos t|^(1/3),
  y = h sign(sin t) |sin t|^(1/3) with an integer cube root, flower and
  petals as polar curves, the dotted frame as circles. A frame is the
  outer outline minus the inner one, filled non-zero as today.
- Same options, same path IR on every platform; goldens for each new
  shape as frame, ball and alignment pattern; existing goldens unchanged.

### API and ABI

- C ABI 0.15: `qr_eye_style.shape` takes 5 squircle, 6 flower, 7 petals and
  8 dotted. No struct changes. Shapes used where they are not allowed (a
  flower frame, a dotted ball) are refused like a diamond frame today.
- Dart: the four `EyeShape` values and `CornerRadii.leaf`. Adding enum
  values breaks exhaustive switches over `EyeShape` in user code; the
  changelog says so.
- `quail_flutter` paints the layers it gets; nothing new there.

### Scannability

- The full read-back suite runs every new shape and the leaf at radii 2,
  2.5 and 3 as finder and alignment frames and balls: every outline,
  module shapes and scales, patterns with solid finders, light and dark
  pages, 3 to 8 pixels per module, versions 1 to 25, clean, blur, noise,
  perspective and tilt, both readers. Results go in
  `benchmarks/eyes-0030.md`; any wrong payload fails.
- A shape or radius enters the safe envelope only where it reads as well
  as today's square frame and square ball on the same images.
- The analyzer judges the new shapes as drawn. If its finder check warns
  on shapes the suite reads (as it does for square frames with circle
  balls), the envelope follows the read-back and the warning stays, as
  ADR 0022 decided; recalibrating the diagonal check is a separate
  decision.

## Verification

- Native tests per shape: determinism, frame ring one module wide, ball
  inside the 3 by 3 area, refusals, mirror of the leaf radii, alignment
  patterns.
- Goldens, Dart parity, Flutter paint-and-decode tests, browser tests on
  both web compilers.
- The gallery's Shapes tab and pattern lab list the new shapes from
  `EyeShape.values`; a gallery section shows each with its badge.

## Consequences

- Four new eye shapes and a leaf preset, judged by the same suite and
  envelope as the rest.
- More eye combinations than the envelope will hold: the analyzer and
  debug warnings report the ones outside.
- `EyeShape` grows; exhaustive switches in user code need new cases.

## Owner decisions (2026-12-04)

- Approved: build all four shapes and the leaf preset.
- Random looks and the analyzer warning were not answered; they follow
  ADR 0029 and ADR 0022: random looks pick a new shape only once the suite
  puts it inside the envelope, and the analyzer keeps its diagonal warning.

## Implementation notes (2026-12-04)

- Squircle outlines are polygons of 128 points, flower and petal outlines
  of 256, walked with the fixed-point sine table and an integer square
  root; a dotted frame is one circle per ring module. Five golden rows
  (squircle, flower, petals, dotted, leaf) match in C++ and Dart; no other
  golden changed.
- The read-back suite (`benchmarks/eyes-0030.md`, 480 images per look, no
  wrong payloads) read square eyes 477 times with zxing-cpp; squircle
  looks 474 or 475, dotted with circle balls 475, the leaf of 2 modules
  476, the leaf of 2.5 461 and of 3 289.
- The suite's dense data hid a failure: with thin modules (squares at 0.8,
  bars at 0.6, chains at 0.7) clean squircle-framed codes read 277 of 480
  at 4 pixels per module and 360 at 3; from version 7 up the reader
  misjudges the squircle's corners before it samples the version blocks.
  At 3 pixels dotted frames read 362 of 480 and the leaf of 2 modules 472,
  against 480 for today's eyes. The envelope guarantees clean reads at 3
  and 4 pixels, so every new shape and leaf radii above 1.5 stay outside;
  `tool/eye_verify_eval.dart` repeats the measurement.
- Random looks in the scannable mode keep today's eyes and draw the same
  looks as before; the `anything` mode picks the new shapes, never a
  ball-only frame or a dotted ball.
- The analyzer rates squircle frames with squircle, circle or flower balls
  and the leaf of 3 modules ok although they lose reads; the envelope
  keeps them out. Its warnings were kept, as decided.
- Worth measuring next: a squarer squircle (a higher exponent) or a
  squircle ball inside a square frame, which keep the finder's corners for
  the version reading. Done on 2026-12-05, below; these notes describe the
  exponent 4 squircle.

## Squircle exponent (2026-12-05)

The owner asked to fix the squircle before committing. Measured in
`benchmarks/eyes-0030.md`, section "Squircle exponent":

- The most likely cause, from the zxing-cpp source and the numbers (not
  traced in a debugger): from version 7 up it fits a square to the rings of
  each finder and uses the corners for its sampling grid, and it skips the
  fit when a ring looks like a circle (nearest over farthest point above
  0.85). An exponent 4 squircle (0.84) is fitted and its curved sides move
  the corners; exponent 3 (0.89) is skipped, and exponents 6 and up have
  sides flat enough for the fit. Rounded frames with radii up to 2.5 read
  every clean thin-module image.
- Clean thin-module reads (a probe with a floating-point outline;
  squircle frame, circle ball, versions 1 to 20, out of 480): exponent 4 read 277 at 4 pixels and 360 at 3; exponent 5
  480 and 438; exponents 3, 6, 8 and 10 read 480 at both. Exponents 6, 7
  and 8 read 960 of 960 at 3, 4, 5 and 6 pixels with versions 1 to 40.
- The read-back suite, limited to the squircle looks and today's square
  eyes, put exponents 6 and 8 at or above today's square eyes (477 of
  480 with zxing-cpp): squircle balls 479 and 480, circle balls 477 and
  477, every perspective and 3 pixel image read. Exponent 4 read 477 and
  473 in the same run.
- Exponent 6 was chosen: it reads as well as 8 and keeps more of the
  squircle's look. The outline walks the sine table as before with an
  integer cube root; only the `eyes-squircle` golden row changed.
- Squircle frames and balls, for finders and alignment patterns, are now
  inside the envelope: every squircle combination (with square, circle,
  squircle, flower and petal balls, and squircle balls in square and
  rounded 1.5 frames) read 480 of 480 clean thin-module images at 3 and
  4 pixels. Flower and petal balls stay outside (square frames read 472
  and 462 of 480 in the suite against 477), as do dotted frames and leaf
  radii above 1.5.
- Random looks: the owner asked for squircles in the scannable mode, as
  the decision of 2026-12-04 foresaw once a shape is inside the envelope.
  Scannable frames are square, rounded or squircle and balls square,
  rounded, circle or squircle, for finders and alignment patterns. Many
  seeds give other eyes; a rounded eye draws its radii from the seed's
  stream, so the logo share and version after it can change too (seed 42
  of the pinned test: logo 0.24 and version 6, was 0.2 and 5).
  `tool/random_eval.dart` reads back all 1000 scannable looks (results in
  `benchmarks/eyes-0030.md`).
