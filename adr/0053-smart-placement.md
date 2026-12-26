# ADR 0053: Smart placement

Status: Accepted (2026-12-26)

## Context

Feature 20 of the roadmap to 1.0: a code dropped on a poster or a photo
often lands on a busy or dark part and stops reading, or is printed too
small for the distance people stand from it.

## Decision

- `placeCode(picture, modules:)` takes any gray or RGBA `FrameView`,
  shrinks it to at most 256 pixels on its long side, and builds summed
  area tables of local contrast (mean absolute difference to the right
  and lower neighbours) and of brightness, so the mean of any square costs
  four lookups.
- It searches squares on a grid of an eighth of their side and scores each
  by its contrast plus a quarter of its darkness, preferring calm, light
  spots for dark modules.
- The smallest square is `minShare` of the short side or, given the
  poster's printed width and a scanning distance, what `QrPrintCheck`
  needs, even past `maxShare`. The square then grows by 15% steps while
  its best score stays within 10% of the smaller one's, up to `maxShare`.
- `QrPlacement` gives the square in picture pixels, its busyness and
  brightness, the minimum side, and `needsPlate` when the spot is busier
  than 0.04 or darker than 0.7, so the code should sit on a light plate.

## Verification

On a synthetic poster, noise on the left and a light gradient on the
right, the square lands on the right with no plate needed; on noise alone
it asks for a plate; and with a 600 mm poster read from 2 m the square is
at least the print check's minimum, though that exceeds the 40% cap.

## Consequences

- The scores are heuristics on luminance only; a colourful but flat area
  counts as calm, which suits dark modules only when it is also light.
