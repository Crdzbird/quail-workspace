# ADR 0088: X-ray view

Status: Accepted (2026-12-26)

## Context

Feature 55 of the roadmap to 1.0, final round: a QR code looks like
noise, and explaining one (in teaching, in docs, or when a design breaks
a code) means pointing at its parts: finders, timing, format bits,
codewords and blocks, the mask. The core already reports every module's
role, codeword and bit (`moduleRoles`, ADR 0047 builds on it); nothing
drew it.

## Decision

- `QrXray.of(code)` in quail classifies every module once as a
  `QrXrayPart`: finder, separator, timing, alignment, format, version,
  dark module, data, error correction or remainder. It comes from the
  core's `ModuleRole`; a data module is a data codeword bit when its
  codeword index (in placement order, interleaved) is below the data
  codeword count of ISO/IEC 18004 Table 9, an error correction bit when
  it is not, and a remainder bit when it carries no codeword.
- Per module it also gives the codeword index, its block
  (`blockOfCodeword`, ADR 0047), the bit within the codeword and whether
  the mask pattern (Table 10) inverted it; per code the data, error
  correction and total codeword counts, the block count, the module count
  of each part and the centre of each codeword, to draw the order.
- `QuailXray` in quail_flutter paints it with a legend: each part in its
  colour, codewords in a hue per block (strong for data, pale for error
  correction), every colour darkened for a dark module and lightened for
  a light one so the code shows through, the placement order as a line
  through the codeword centres (`showOrder`) and dots on the modules the
  mask inverted (`showMask`). The legend lists each part with its module
  count and the codeword totals. `XrayPainter` does the painting.

## Verification

- Codeword totals, data codewords, blocks and remainder bits match
  ISO/IEC 18004 Tables 1 and 9 for 1-M (26, 16, 1, 0), 2-L (44, 34, 1,
  7), 5-Q (134, 62, 4, 7), 7-L (196, 156, 2, 0), 10-H (346, 122, 8, 0),
  14-M (581, 365, 9, 3), 21-Q (1156, 512, 23, 4) and 40-L (3706, 2956,
  25, 0), and every codeword index appears, 8 bits each.
- For the same eight symbols the part counts add up to the module count
  and are 147 finder, 45 separator, 30 format, 1 dark module, 36 version
  modules from version 7, 25 per alignment pattern, and timing modules
  `2 * (size - 16)` less 5 for each alignment pattern that sits on a
  timing line.
- The mask flag matches mask 3's rule on version 5-Q, only in the data
  region.
- The painted X-ray of a version 7 code, without the order line, on a
  white margin, still reads back as the code; the widget's legend shows
  147 finder, 30 format and 36 version modules and 124 data and 72 error
  correction codewords.

## Consequences

- QR codes only, not Micro QR or rMQR: their structure differs and the
  core's roles cover QR.
- The view shows the code's structure, not what a photo of it looks
  like; damage or a reader's sampling are other features (ADR 0047,
  ADR 0062).
- The order line crosses the whole symbol on large versions and gets
  busy; it can be turned off.
