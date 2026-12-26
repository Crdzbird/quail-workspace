# ADR 0077: Colour layers

Status: Accepted (2026-12-26)

## Context

Feature 44 of the roadmap to 1.0, second wave: three codes in one
symbol, so a single print carries three times the data, while any
ordinary scanner still reads one normal code. Ordinary scanners convert
a colour frame to grey and keep only its brightness, so whatever is
placed in the colour, at equal brightness, is invisible to them.

## Decision

- `colorLayers(first, second, third)` encodes the three texts at one
  level (M by default) and at one version, the smallest that holds the
  largest, so their modules line up. `QrColorLayers` keeps the three
  codes.
- Each module gets one of eight colours, built in BT.601 YCbCr: the first
  layer sets the luma (Y 60 dark, 210 light), the second the blue chroma
  (Cb -25 dark, +25 light), the third the red chroma (Cr -25 dark, +25
  light). All eight fall inside sRGB without clipping, so a BT.601 grey
  conversion gives exactly the first layer's luma (up to rounding).
- `QrColorLayers.rasterize` gives RGBA pixels, `colorLayersSvg` an SVG
  with one path per colour (runs of a colour on a row merged), and
  `QuailColorLayers` in quail_flutter paints the same paths. The quiet
  zone is white.
- `readColorLayers(photo)` reads the first layer as any scanner would:
  grey with BT.601 weights, the still image pipeline. The reader's corners
  give the homography of print grading (ADR 0062); each module's colour is
  averaged at its centre over a sixth of a module, turned into Cb and Cr,
  and split at the middle of the 5th and 95th percentiles of each. The
  two chroma layers are redrawn as clean black and white codes, 4 pixels
  a module, and read by quail's reader, so error correction repairs
  modules sampled wrong. A grey photo gives only the first text.

## Verification

- Tests: the three texts of 30 characters share version 3 and all eight
  colours occur; the rendering at 6 pixels a module reads back all three;
  so does a copy blurred by a box of radius 1 pixel (three passes, per
  channel) with Gaussian colour noise of 8 levels per channel; in grey,
  the ordinary reader finds only the first text, and `readColorLayers`
  only the first; the SVG has 8 paths. In quail_flutter, the painted
  widget captured from the screen reads back all three, and its grey
  capture reads as the first. The quail tests pass on the VM and in Chrome
  compiled to JavaScript and to WebAssembly.
- Limits, `dart run tool/layers_robustness.dart`, the same three texts at
  8 pixels a module, blur in the scan simulator's unit (ADR 0048), "yyy"
  meaning all three layers read:
  - without noise and with noise of 8 levels, all three read up to blur
    0.75, and none at 1.0; a plain black and white rendering of the first
    code also reads up to 0.75 and fails at 1.0;
  - with noise of 16 levels, at blur 0.75 the first and third read and
    the second does not; with noise of 24 or 32, all three read up to
    blur 0.5 and none at 0.75;
  - shrunk to 6, 5, 4, 3, 2.5 and 2 pixels a module, all three read,
    with and without noise of 8;
  - converted to grey by a plain average of red, green and blue instead
    of BT.601, the ordinary reader still reads the first text.

## Consequences

- The first layer has less contrast than black on white (luma 60 against
  210), and the chroma layers fail first when noise is strong.
- All measurements are on synthetic images. Real cameras add white
  balance, colour casts, chroma subsampling and compression, which can
  smear chroma more than luma; the split at the middle of each chroma
  range adapts to casts, but prints and phones were not tested.
- The three codes share a version, so the capacity is three times that
  of the version the largest payload needs; a short and a long payload
  together waste part of it.
- Printing needs colour reproduction close to sRGB; the colours are
  muted, and a design cannot pick its own palette.
