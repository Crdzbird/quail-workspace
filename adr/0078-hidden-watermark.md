# ADR 0078: Hidden watermark

Status: Accepted (2026-12-26)

## Context

Feature 45 of the roadmap to 1.0, second wave: a second, nearly
invisible message in the shapes of the modules, which only quail reads,
for example a batch number or a short brand mark that tells genuine
prints from look-alikes. Standard decoding must not suffer: scanners
sample module centres, so the message has to live away from them.

## Decision

- `watermarkCode(code, message)` gives each dark data module a pair of
  small square notches cut from opposite corners: top left and bottom
  right, or top right and bottom left, `notch` of a module wide (0.2 by
  default, 8% of the module's area). Finder, timing, alignment, format
  and version modules stay square, and module centres are untouched.
- The message and its CRC-16 (CCITT-FALSE) are spread over the data
  modules in reading order: slot i carries bit i modulo the bit count,
  flipped by a fixed pseudo-random whitening bit so the notches look
  random whatever the message. Light modules carry nothing, so each bit
  rests on the dark modules among its slots. `watermarkCapacity` is the
  longest message whose every bit falls on at least five dark modules
  (`watermarkRepeats`); longer messages are refused.
- `QrWatermark` gives the notches, polygons (also for `watermarkSvg` and
  `QuailWatermarkCode` in quail_flutter, which paints them with the glyph
  painter of ADR 0050) and an exact grey raster.
- `readWatermark(photo)` reads the code with the still image pipeline,
  maps module coordinates through the homography of the reported corners
  (as print grading does, ADR 0062), classifies each data module by its
  centre, and for each dark one takes the brightness, sampled bilinearly
  at the notch centres, of the top left and bottom right corners minus
  that of the other two. Neighbours on the four sides brighten both
  pairs alike and cancel. The differences are summed per bit, the sign
  gives the bit, and each length that the dark modules can carry is tried
  until the CRC-16 matches.

## Verification

Tests: a version 5 code holds 6 bytes; "quail" hidden in it reads back
from a rendering at 10 pixels a module, after a blur of radius 2 pixels
(0.4 module in the scan simulator's unit, ADR 0048) and after shrinking
to 4 pixels a module; the code reads with the same unused error
correction as the plain code; four plain codes give no watermark; 7
bytes and an empty message are refused; polygons cut the right corners
and the SVG has one path per polygon. In quail_flutter the painted widget,
captured from the screen, gives both the text and the watermark. The
quail tests pass on the VM and in Chrome compiled to JavaScript and to
WebAssembly.

Measured with `dart run tool/watermark_survival.dart`, "quail" in the
same version 5 code at 10 pixels a module:

- Capacity of the code of the same link at each version, level M: 1 byte
  at version 3, 2 at 4, 6 at 5, 5 at 6, 9 at 8, 16 at 10, 24 at 15 and
  43 at 20. Capacity depends on the code's own dark modules: the
  gallery's pub.dev link holds 3 bytes at version 5 and 7 at version 6.
- Blur: with notches of 0.15 or 0.2 module the watermark reads up to blur
  0.4 and fails from 0.6; with 0.25 or 0.3 it reads up to 0.6 and fails
  from 0.8.
- Shrinking: with every notch size tried it reads at 8, 6, 5, 4, 3 and 2
  pixels a module.
- Tilt: with 0.2 notches it reads at 15, 30 and 45 degrees.
- Standard decoding: the reader's unused error correction is 1.00 with
  and without the watermark at blur 0 to 0.6 and at every shrink; at
  blur 0.8 it is 0.90 with the watermark and 0.81 without; at blur 1.0
  0.27 for both.
- False finds: none in 300 plain codes rendered at 6 pixels a module.

## Consequences

- Capacity is small: a few bytes in small codes, tens in large ones; it
  suits an id or a check value, not a second payload.
- The watermark fails before the code does: the code still reads at blur
  0.6, 0.8 and 1.0, where notches of 0.2 are already lost. Larger notches survive more blur
  and are easier to see.
- The images are synthetic and aligned to whole pixels; ink spread,
  print resolution and camera noise were not measured, and shrinking by
  area averaging may be kinder than a real lens.
- Anyone who knows this record can read or copy the watermark: it marks
  prints, it does not authenticate them (signed codes, ADR 0054, do).
- The CRC-16 is checked for each candidate length, so a plain code has
  a small chance of a false find, about one in 65,536 per length tried;
  none was seen in 300 codes.
