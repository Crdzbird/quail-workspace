# Code silhouettes (ADR 0021)

Recorded 2026-11-20 on an Apple M3 Max (macOS 26.6.2), release build.

## Decode rate on light and dark pages

`quail/native_test/tools/outline_eval.cpp`: every outline of the silhouette
catalogue (`native_test/support/silhouette_catalog.cpp`: the built-ins,
both fits, outer padding, the heart, star, shield, speech bubble and
hexagon presets, and three seeded random custom outlines) with square
modules, quiet zones of 4, 2 and 1 module, on a light page (the page has
the background colour) and a dark page (everything outside the outline is
dark), under four conditions (clean, box blur radius 1, noise 60,
perspective tilt): 360 images, payloads rotating between the three corpus
payloads (levels M, Q and H). Each image is read by zxing-cpp alone and
with the second chance.

Built 360, refused 0, wrong payloads 0 (in 720 reads).

| Outline / page | zxing-cpp | + second chance | Images |
|---|---|---|---|
| outline-circle / dark | 12 | 12 | 12 |
| outline-circle / light | 12 | 12 | 12 |
| outline-circle-padding-2 / dark | 12 | 12 | 12 |
| outline-circle-padding-2 / light | 12 | 12 | 12 |
| outline-circle-quiet-zone / dark | 12 | 12 | 12 |
| outline-circle-quiet-zone / light | 12 | 12 | 12 |
| outline-heart / dark | 12 | 12 | 12 |
| outline-heart / light | 12 | 12 | 12 |
| outline-hexagon / dark | 12 | 12 | 12 |
| outline-hexagon / light | 12 | 12 | 12 |
| outline-random-1 / dark | 12 | 12 | 12 |
| outline-random-1 / light | 12 | 12 | 12 |
| outline-random-2 / dark | 12 | 12 | 12 |
| outline-random-2 / light | 12 | 12 | 12 |
| outline-random-3 / dark | 12 | 12 | 12 |
| outline-random-3 / light | 12 | 12 | 12 |
| outline-rounded-square / dark | 12 | 12 | 12 |
| outline-rounded-square / light | 12 | 12 | 12 |
| outline-shield / dark | 12 | 12 | 12 |
| outline-shield / light | 12 | 12 | 12 |
| outline-speech-bubble / dark | 12 | 12 | 12 |
| outline-speech-bubble / light | 12 | 12 | 12 |
| outline-square-padding-2 / dark | 12 | 12 | 12 |
| outline-square-padding-2 / light | 11 | 12 | 12 |
| outline-squircle-4 / dark | 12 | 12 | 12 |
| outline-squircle-4 / light | 12 | 12 | 12 |
| outline-squircle-8 / dark | 12 | 12 | 12 |
| outline-squircle-8 / light | 12 | 12 | 12 |
| outline-star / dark | 12 | 12 | 12 |
| outline-star / light | 12 | 12 | 12 |

| Quiet zone / page | zxing-cpp | + second chance | Images |
|---|---|---|---|
| quiet zone 1 / dark | 60 | 60 | 60 |
| quiet zone 1 / light | 60 | 60 | 60 |
| quiet zone 2 / dark | 60 | 60 | 60 |
| quiet zone 2 / light | 60 | 60 | 60 |
| quiet zone 4 / dark | 60 | 60 | 60 |
| quiet zone 4 / light | 59 | 60 | 60 |

Every image decodes. This is with the one module of clearance that
`SilhouetteFit.symbol` keeps (below); without it, the first measurement
of the same set on a dark page decoded only 3 of 12 speech bubbles, 8 of
12 rounded squares and hexagons and 9 of 12 squircles, because the
outline cut the quiet zone right next to the finder patterns.

## How much tighter the symbol fit is

Canvas width in modules for the short corpus payload forced to versions 3
and 10, with `SilhouetteFit.symbol` and `SilhouetteFit.quietZone`, and the
time to build the geometry of a version 40 code with the symbol fit:

| Outline | v3 symbol / quiet zone | v10 symbol / quiet zone | v40 build ms |
|---|---|---|---|
| circle | 45 / 53 | 85 / 93 | 2.44 |
| rounded-square | 37 / 43 | 67 / 75 | 2.10 |
| squircle-4 | 37 / 45 | 71 / 79 | 2.97 |
| squircle-8 | 37 / 41 | 65 / 71 | 3.15 |
| hexagon | 49 / 59 | 95 / 103 | 4.54 |
| heart | 79 / 93 | 149 / 163 | 26.71 |
| star | 87 / 103 | 163 / 181 | 11.93 |
| shield | 45 / 53 | 85 / 93 | 7.56 |
| speech-bubble | 53 / 63 | 99 / 109 | 10.33 |
| random-1 | 69 / 81 | 129 / 143 | 10.13 |
| random-2 | 67 / 79 | 127 / 139 | 8.39 |
| random-3 | 65 / 79 | 123 / 137 | 9.48 |

The symbol fit saves 4 to 18 modules of width. Polygon outlines cost more
to build than the built-ins (every decoration cell is tested against
every edge); the heart, with 48 vertices, is the slowest at 26.7 ms for a
version 40 code.

## Binary size (ADR 0011)

`libquail.so` in a release APK of the gallery:

| ABI | M7 and M8 | With silhouettes | Budget | Used |
|---|---|---|---|---|
| arm64-v8a | 856,504 | 862,408 | 917,504 | 94.0% |
| armeabi-v7a | 744,664 | 751,960 | 786,432 | 95.6% |
| x86_64 | 921,472 | 928,112 | 983,040 | 94.4% |

Generator only (`reader: false`): 188,200, 170,224 and 201,192 bytes
against budgets of 229,376, 212,992 and 245,760.

## Rendering checks

- `quail_flutter/test/render_decode_test.dart` renders every built-in and
  preset outline with `QuailCode` (transparent outside the outline, so a
  dark page) and decodes the capture: all decode.
- `quail_flutter/test/shape/outline_golden_test.dart` keeps a golden for
  each outline with a shaped gradient background.
- `quail/test/goldens/geometry.txt` holds IR, SVG, PDF and raster hashes
  for the 15 catalogue outlines; the Dart parity test reproduces 12 of
  them through the public API (the random outlines are C++ only).
