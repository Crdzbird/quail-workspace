# ADR 0015: Logo solver and excavation

Status: Accepted (2026-11-19)

## Context

R5 requires logos placed from the Reed-Solomon budget instead of by eye
(evidence E2: excavation chosen by eye breaks codes in many libraries). A
logo covers modules; each covered data or error correction module can
corrupt the codeword it belongs to, and each codeword belongs to exactly
one block. A block of `e` error correction codewords corrects up to
`floor(e / 2)` wrong codewords.

## Decision

- The solver works in fixed-point module units (ADR 0006) on a symbol of a
  given version and level. The logo is a rectangle, rounded rectangle or
  circle with a centre, size, corner radius and padding ring; the padded
  shape is the excavation shape.
- A module is excavated when its cell overlaps the padded shape at all.
- The logo must not overlap a finder, separator, timing, format or version
  module or the dark module; otherwise the solver reports
  `touches_function_patterns`.
- Alignment patterns under the logo are kept by default (`keep_alignment`):
  they are not excavated, they stay drawn above the logo, and the app clips
  its artwork out of their 5 x 5 area, so they are not damaged (R5). In
  versions 7 to 13, 21 to 27, 35, 37, 38 and 40 an alignment pattern covers
  the centre module (computed from Table E.1), so without this no centred
  logo would fit those 18 versions. With `keep_alignment` off, any overlap
  is refused.
- For every block, the solver counts the distinct codewords (data or error
  correction) with at least one excavated module and requires that count to
  stay within `floor(floor(e / 2) * numerator / denominator)`. The default
  is half (1 / 2), leaving the other half for blur, print and camera error.
  The margin study in M4 records decode rates for other fractions.
- The solver reports the worst block's use, the allowed count and the
  largest safe size of the same shape and aspect at the same centre
  (integer binary search).
- Excavated modules are omitted from the data layer of the geometry
  (`hidden` mask in `qr_geometry_options`). The app draws the logo itself.
- Raising the error correction level to make a logo fit is the caller's
  choice (the Flutter widget offers `autoRaiseEcc`), because it re-encodes
  the payload and can change the version.

## Consequences

- Logo safety is computed, testable and explainable per block.
- The budget assumes errors, not erasures: zxing-cpp and most decoders do
  not know which modules a logo covers, so each covered codeword counts as
  a full error.

## Amendment: logos sized by share (2026-11-21)

The owner found gallery logos small: a logo asked for in modules on a
short payload is shrunk to what the small code holds. Measured with
`solveLogo` at level H, budget one half, rect logos centred: the largest
share of the symbol's width a logo may take is 13.8% at version 3, 18.2%
at version 4, 21.6% at version 5, 29.3% at version 6, 28.1% at version 10
and 33.9% at version 40; it does not grow steadily with the version
(version 7 holds 22.2%). Circle logos hold a little more.

Owner decision: a logo can be sized as a share of the code's width.

- `QrLogo.share(share, {aspect, ...})`: a centred logo `share` of the
  symbol's width wide (above 0, at most 1), `aspect` times as tall; its
  corner radius is a share of the logo's width. `forSymbol(size)` resolves
  it to modules; `solveLogo` and `QrSafeEnvelope` resolve it for the code
  they are given.
- The Flutter widget tries versions from the payload's own upward and, at
  each, levels from the requested one up to H when `autoRaiseEcc`; the
  first code where the logo fits at its share wins. When none does up to
  `maxVersion`, the logo shrinks on the code where it came closest.
- Logos sized in modules keep the old behaviour. No C ABI change.

