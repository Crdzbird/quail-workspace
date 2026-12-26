# ADR 0064: Picture codes

Status: Accepted (2026-12-26)

## Context

Feature 31 of the roadmap to 1.0: a code that is also a picture, a
portrait, a product, a logo, rendered into the modules rather than
placed on top. Scanners sample module centres; the rest of each module is
free to carry the picture, as in halftone QR codes.

## Decision

- `pictureCode(code, text, image, cameraBlur:)` splits every module into 3
  by 3 sub-cells. The picture, centre cropped to a square, resampled to
  one brightness per sub-cell and stretched to the full range, is
  dithered into the free sub-cells by Floyd and Steinberg's error
  diffusion. Finder, separator, timing, alignment, format and version
  modules stay solid.
- Each data module keeps its own colour in its centre sub-cell. The result
  is rasterized and read back twice, sharp and blurred by `cameraBlur`
  modules of Gaussian spread (0.15 by default, three box blurs); when
  either read fails, each module keeps its centre cross (5 of 9
  sub-cells), then the whole module. `QrPicture` reports the cells, the
  protection used and whether it read.
- Codes should be encoded at level H. `QuailPictureCode` in quail_flutter
  loads any `ImageProvider`, builds the picture code and paints its dark
  sub-cells with quail's brushes.

## Measurements

A gradient picture in a level H code of `https://example.com/picture`
reads with the centre kept up to a blur spread of about 0.16 module, with
the cross up to about 0.38, and as a plain code up to about 0.50. Flat
black, white and grey pictures and noise read at the first level with
the default check.

## Verification

Tests check that pictures show (more than a tenth of the sub-cells differ
from the plain code), that every centre keeps its module's colour, that a
stricter `cameraBlur` of 0.3 moves to the cross and still reads, that
flat pictures read, and that the widget's drawing reads back.

## Consequences

- Picture codes trade blur tolerance for the picture; `cameraBlur` sets
  the balance, and print size should follow `QrPrintCheck` with room to
  spare.
- Colour pictures are drawn in one ink; colour halftones are left for
  later.
