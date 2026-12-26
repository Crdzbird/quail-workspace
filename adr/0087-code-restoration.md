# ADR 0087: Code restoration

Status: Accepted (2026-12-26)

## Context

Feature 54 of the roadmap to 1.0, final round: a worn sticker, a faded
door sign or a scuffed asset label still reads, but its file is long
gone. Reading the payload and encoding it again usually gives a
different code: another version, level or mask, or other segments. A
reprint should be the same code, module for module, so that records,
photos and anything matched against the old picture keep working.

## Decision

- `restoreCode(photo)` reads the code with the still image pipeline. A
  read result carries the version, level and mask (`QrSymbolInfo`) and
  the payload bytes as stored (`QrReadResult.rawBytes`), but not the
  codewords or the segments, so those are found by trying.
- `restoreCandidates` re-encodes the payload with the reference encoder
  at exactly the read version, level and mask, with no level boost:
  quail's optimal segments with each ECI policy (auto, always, never),
  one byte segment, and one byte segment after an ECI 26 (UTF-8) header,
  as many other encoders write. Encodings that do not fit are dropped and
  each distinct matrix is kept once.
- Every module centre of the photo is sampled through the symbol's
  corners by the print grading sampler of ADR 0062, now shared as
  `samplePhotoGrid` (and used by `gradePrint` itself), and thresholded
  halfway between its light and dark levels.
- `QrRestoration` keeps the candidate that differs from the photo in the
  fewest modules: the code, the text, the differing modules (`damaged`,
  with `damagedShare`) and how many encodings were tried. Null when no
  QR code reads, the symbol is mirrored, or no encoding fits.

## Verification

- Damage and photo, as in the tests: the code rendered at 8 pixels a
  module, 4 random dark and light blots of 1.5 modules off the finders
  (the damage map's blots, ADR 0047), then the simulator's operations
  (ADR 0048): a blur of 1 pixel, a 20 degree tilt, resampling to 5
  pixels a module and sensor noise.
- 48 quail codes (6 payloads: URLs, text, digits, accented text, a
  Wi-Fi string; all 4 levels; smallest version and version 6 or more):
  43 still read after the damage, and all 43 were restored identical
  module for module. The other 5, small codes, did not read at all.
- The 6 payloads encoded by other means at version 4 or more, level M:
  one byte segment, 6 of 6 restored exactly; ECI 26 then one byte
  segment, 6 of 6. In these 12 restorations 10 to 17 modules differed
  from the photo (0.9% to 1.6%), the blots. Each payload took 2 to 4
  distinct encodings.
- The same payloads split into two byte segments, a choice no candidate
  makes: 0 of 6 restored exactly, and the best candidate differed from
  the photo in 89 to 128 modules (8.2% to 9.4%).
- The restored code renders and reads back to the same text.

## Consequences

- Exact only when the original's segments are among the candidates:
  codes from quail, and from encoders that write one byte segment with
  or without an ECI 26 header. Other segment splits, Kanji mode,
  structured append, FNC1 and character sets other than UTF-8 give a
  code that reads the same but is not identical. A `damagedShare` far
  above the visible damage (several percent, against about 1% here)
  shows this; the restoration should then not be called exact.
- A different pad pattern or a nonstandard terminator, which some
  encoders write, is not reproduced either.
- The photo must still read: restoration finds the encoding, it does not
  repair more than the reader's error correction can.
