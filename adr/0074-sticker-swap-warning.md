# ADR 0074: Sticker-swap warning

Status: Accepted (2026-12-26)

## Context

Feature 41 of the roadmap to 1.0, second wave: a common phishing trick
is a sticker with the scammer's code stuck over the real code on a
poster, a parking meter or a menu. The payload alone cannot show it; a
photo sometimes can: part of the real code peeks out, the sticker casts a
shadow, or its edge cuts through the quiet zone.

## Decision

- `QrStickerCheck.of(photo)` reads the photo with the still image
  pipeline, keeping symbols found but not decoded, takes the largest
  decoded code and returns its payload, a set of `QrStickerReason`s and a
  `risk`, in the shape of `QrLinkCheck` (ADR 0046): a set of reasons, a
  `clean` getter and a `warn` getter, true from a risk of 0.5.
- The risk is one minus the product of one minus each reason's weight:
  - `secondCode` (0.7): another symbol, read or only detected, overlaps
    the code's quiet zone, grown to 3 modules;
  - `partialCode` (0.5): a finder pattern that belongs to no symbol found
    shows within one code width of the code. Finder patterns are found by
    1:1:3:1:1 runs across and down, then checked at module spacing: the
    centre and outer ring must be darker, and the light ring lighter, than
    the middle gray by a fifth of the symbol's contrast; their module size
    must be 0.4 to 2.5 times the code's;
  - `shadow` (0.5): on at least one side, the mean light of a band
    parallel to the symbol, between 0.75 and 3.75 modules out, dips below
    both the band next to the symbol and the band a module further out by
    more than 0.15 of the contrast;
  - `stickerEdge` (0.3): on two or more sides, the mean light from 1 to
    3.5 modules out, plus its spread along the side, differs from the band
    next to the symbol by more than a quarter of the contrast;
  - `surroundingsBreak` (0.2): the same, 5 to 7.5 modules out, on three or
    more sides.
- Bands are sampled through the symbol's corners (the homography of
  ADR 0062's grading), 17 points along the middle 70% of each side, every
  quarter module outward, with the doctor's module sampling (ADR 0072)
  giving the contrast. No code decoded means no evidence and risk 0.
- The check runs on demand on a photo, like `QrLinkCheck` on a link,
  not on every frame. For a live scanner, `StickerGuard.of(controller)`
  in quail_flutter keeps the latest camera frame and runs the check once
  for each new payload the scanner reads; its `check` holds the result.
  A test drives it with a fake camera and the real reader: a sticker
  composite is warned about, an honest print is not, and a payload read
  again is not checked again.

## Verification

Tuned only on synthetic composites, 520 pixels square: a poster of slow
waves of light with grain, its code (`https://cafe.example/menu/table/42`)
at 6 pixels per module with a 4 module white quiet zone, and a sticker of
`https://evil.example/pay` with 1, 2 or 3 modules of white margin pasted
over it at six offsets, with and without a 3 pixel shadow down and right,
plus stickers that cover the whole code. On this Mac (VM), the honest
checks below took 5 to 18 ms each.

| Composite | Risk | Warned |
|---|---|---|
| code on flat paper | 0.00 | no |
| code on the poster | 0.20 | no |
| code in a wider white panel | 0.00 | no |
| code with a frame outside its quiet zone | 0.20 | no |
| two honest codes side by side | 0.20 | no |
| quiet zone of 2 or of 3 modules | 0.44 | no |
| frame printed 3 modules from the code, inside its quiet zone | 0.72 | yes |
| 39 sticker composites | 0.72 to 0.86 for 36 | 36 of 39 |

The three missed stickers sit exactly over the original's white panel
with no shadow (margins 2 and 3 at no offset: risk 0.20; a larger sticker
on a wider panel: 0.00): the photo shows nothing of the original. The
tests check that the first five honest prints are not warned about,
that 35 of the warned sticker composites are, that a second code in
the quiet zone gives `secondCode` and a risk of at least 0.7, and one
known miss; they pass on the VM and in Chrome with dart2js and dart2wasm.

## Consequences

- The check is tuned on synthetic images only. Real photos add blur,
  perspective, uneven light, glossy stickers, curved surfaces and real
  poster art; every threshold and weight needs checking against real
  photos of swapped and honest codes before the warning can be trusted.
- A sticker that covers the original and its white panel completely,
  casts no visible shadow and leaves no part of the original in view
  cannot be told from an honest print.
- Honest prints with a quiet zone under 3.5 modules, or a frame inside
  it, look like a sticker's edge or shadow: a frame inside the quiet zone
  is warned about, a narrow quiet zone reaches 0.44. Both break ISO/IEC
  18004's 4 module quiet zone anyway.
- The `shadow` dip also catches dark modules of a covered code showing
  next to the sticker, so its name describes the usual cause, not the
  only one.
- A clean check does not prove a code genuine; signed codes (ADR 0054)
  do.
