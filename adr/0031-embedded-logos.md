# ADR 0031: Logos the code wraps

Status: Accepted (2026-12-26)

## Context

The owner found that logos look stacked on top of the code instead of
embedded in it (2026-12-26). Rendered with quail_flutter 0.1.0-dev.1 and
read from the source the same day:

- The solver (ADR 0015) clears every module the logo's padded shape
  touches: a rectangle, rounded rectangle or circle. A logo with
  transparent parts sits in an empty box much larger than what shows.
- A share logo (`QrLogo.share`) is `share * size` modules wide, so its box
  rarely ends on module edges and the light ring around it is uneven.
- In versions 7 to 13, 21 to 27, 35, 37, 38 and 40 an alignment pattern
  sits under every centred logo. It is kept and drawn above the logo
  (ADR 0015), which is the most visible sign of a logo pasted on top.
- The logo is always painted in its own colours.

Measured with `quail/tool/alignment_logo_study.dart`: 84 codes, versions 7
to 13 at level H, each with the largest logo the solver accepts, seen
straight and tilted (0, 0.35, 0.6 and 0.8 radians), once with the
alignment patterns under the logo kept and once hidden too.

| Reader | Kept | Hidden |
|---|---|---|
| quail (zxing-cpp and second chance) | 84, 84, 84, 82 | 84, 84, 84, 83 |
| Apple Vision | 84, 77, 60, 44 | 84, 79, 66, 29 |

Apple's reader, used by iPhone cameras, needs the alignment pattern at the
steepest tilt, so hiding it is not an option.

## Decision

- The excavation can follow the artwork. `QrLogo.artwork` (a
  `LogoArtwork`: up to 512 by 512 cells laid over the logo's box, non-zero
  where the artwork shows) makes the solver clear only the modules within
  the padding of a visible cell inside the shape. The budget check is
  unchanged, so a logo with transparent parts may grow larger. C ABI 0.17
  appends `artwork`, `artwork_width` and `artwork_height` to
  `qr_logo_options`; zero-initialised callers clear the whole shape as
  before.
- `QuailLogo` measures its image (alpha of at least 24 of 255, drawn
  contained in the logo's box on a grid 96 cells wide) once it is decoded
  and follows the artwork by default (`followArtwork`). Until then the
  whole shape is cleared; the swap starts no transition.
- A share logo is snapped so that its padded box ends on module edges, at
  most one module from its share, and shrinks onto the grid too.
- A share logo prefers a code with no alignment pattern under it: when the
  first code where it fits has one, a smaller code where the logo, shrunk
  to at least 85% of its size, covers none wins, else a code up to two
  versions larger where it fits whole. Otherwise the pattern is kept and
  drawn above the logo, as before.
- `QuailLogo.tint` paints the artwork in the data brush, keeping only its
  alpha, so a one-colour logo takes the code's colour or gradient.

## Consequences

- Logos look part of the code: the modules wrap them with an even ring.
- The solver's guarantee is unchanged: it checks the modules actually
  cleared. The six logo looks of `quail_gallery/tool/logo_looks_test.dart`
  decode with Apple Vision, and the tests read wrapped and tinted logos
  with quail.
- A logo may appear a frame later with its final excavation; callers that
  build scenes directly (`buildScene`) pass `artwork` themselves.
