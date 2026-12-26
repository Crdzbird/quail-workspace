# ADR 0085: Overlay codes

Status: Accepted (2026-12-26)

## Context

Feature 52 of the roadmap to 1.0, final round: two transparent prints
that each look like random noise, and that show a scannable code when
laid one on the other. A courier carries one film and the parcel the
other; an envelope window shows a code only over the right card. Naor
and Shamir's visual cryptography (1994) does this without any
computation at the reading end: the eye, or a camera, stacks the two.

## Decision

- `overlayCode(code, quietZone:, random:)` makes `QrOverlayCode`: every
  module of the code and of a quiet zone (4 modules) becomes 2 by 2
  subpixels, two of them black. The first share picks one of two
  patterns at random for every module, `Random.secure` by default; the
  second repeats the pattern on light modules and takes its complement
  on dark ones. Stacked, a dark module is fully black and a light one
  half black. Either share alone is a fair coin per module, drawn
  without looking at the code, so it carries nothing about it.
- The patterns are the two diagonals (top left with bottom right, top
  right with bottom left), not Naor and Shamir's six ways to choose two
  of four. In a first run, perfectly aligned and with 4 random splits,
  the six patterns read in 0, 0, 1, 3 and 0 of 4 splits at a blur of 0
  to 4 pixels, the diagonals in 0, 4, 4, 4 and 0: blurred, a light
  module of diagonals is an even grey, while the six patterns leave
  clumps that binarizers take for dark modules.
- Each share has a 7 subpixel border with an alignment cross in every
  corner, the same on both, to lay them in register. `rasterize(share,
  scale:)` gives grey pixels (0 black, 255 clear), `overlaySvg` one black
  path on a clear ground, `subpixelMm` (0.5) apart, for printing on film.
- `stack(scale:, dx:, dy:)` simulates the films laid together, each
  pixel the darker of the first share and the second moved by a
  fraction of pixels, sampled bilinearly.
- `readOverlay(photo)` reads a stack: as it is, then smoothed by box
  blurs of 1, 2, 3, 4, 6 and 8 pixels, since a camera sharp enough to
  resolve the subpixels sees light modules as a checkerboard.

## Verification

- Tests: stacked, every dark module of a version 3 code has 4 black
  subpixels and every light one 2, while each share has 2 per module;
  the shares agree exactly on light modules; the stack at 2 pixels a
  subpixel reads, also a quarter subpixel off, and not a whole subpixel
  off; neither share alone reads; over 20 seeded splits, pattern use is
  within 1% of half and independent of the module's darkness (chi-square
  below 6.63, 1 degree of freedom); a seed repeats the shares and the
  default never does; the SVG has one path, no background and the marks.
  They pass on the VM and in Chrome compiled to JavaScript and to
  WebAssembly.
- `dart run tool/overlay_tolerance.dart`: over 100 splits of a version 3
  code, share 1 used pattern 9 for 68,432 of 136,900 modules and share 2
  for 68,444; the chi-square of pattern against darkness was 0.000 and
  0.008.
- The same tool stacks at 4 pixels a subpixel (8 a module), the second
  share moved by a fraction of a subpixel, blurred, and reads 8 splits
  with the still image pipeline and then with `readOverlay`. Reads by
  `readOverlay`, out of 8:

  | Shift (subpixels) | 0 | 0.1 | 0.2 | 0.25 | 0.3 | 0.4 | 0.5 |
  |---|---|---|---|---|---|---|---|
  | across, blur 0 | 8 | 8 | 8 | 8 | 8 | 1 | 0 |
  | across, blur 2 px | 8 | 8 | 8 | 8 | 8 | 1 | 0 |
  | down, blur 2 px | 8 | 8 | 8 | 8 | 8 | 2 | 0 |
  | diagonal, blur 1 px | 8 | 8 | 8 | 7 | 1 | 0 | 0 |
  | diagonal, blur 2 px | 8 | 8 | 8 | 8 | 4 | 0 | 0 |
  | diagonal, blur 3 px | 8 | 8 | 7 | 0 | 0 | 0 | 0 |

  Nothing read at 0.75 or 1 subpixel, nor at a blur of 4 pixels even in
  register. Without smoothing, no sharp stack read at all, and blurred
  stacks read as often or less often (diagonal, blur 1 px, 0.2
  subpixel: 3 against 8). Shrunk by area, unblurred, to 6 and 4 pixels a
  module, every split read up to 0.3 subpixel across, and 7 and 1 at
  0.4; at 3 and 2 pixels a module, none did.

## Consequences

- Registration is the hard part: the films must stay within about a
  quarter of a subpixel, an eighth of a module, of each other; at the
  default 0.5 mm subpixel that is 0.125 mm. Pins, a frame or the
  corner crosses are needed; hand alignment is a fiddle.
- The stacked code has half the contrast of a printed one (black on 50%
  grey), so it fails sooner under blur, and readers that do not smooth
  fail on sharp photos; `readOverlay` decodes up to seven times.
- Film, ink spread, the gap between the films (parallax) and light
  through the film were not modelled; all numbers are on synthetic
  images.
- A share is perfectly secret only once: two codes split with the same
  first share leak their difference. Each share also shows the code's
  size, so its version.
