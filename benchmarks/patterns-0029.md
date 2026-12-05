# Pattern styles (ADR 0029)

Recorded 2026-12-04 on an Apple M3 Max with a Release build of
`native_test/tools/patterns_eval` and, for random looks,
`dart run tool/random_eval.dart` in `quail`. Every image is drawn by the
core rasterizer, its grays remapped to 30 to 225 and framed by a 24 pixel
margin. Payloads and levels rotate through the corpus payloads at M, Q and
H. Light coverage is 0.12 throughout. "quail" is the quail reader without
the second chance. Every run below uses the vendored zxing-cpp with
`patches/0001-qr-degenerate-finder-set.patch` (see the last section).

## Full sweep

Every style at a pitch of 1/4, 1/3 and 1/2 module, dark coverage 0.8, 0.9
and 1.05, finders solid and patterned, three outlines (square, circle and a
seamless heart), a light and a dark page (the dark page only with an
outline) and four conditions (clean, box blur 1, noise 60, perspective),
at 6 pixels per module: 3024 images, 6 minutes 37 seconds.

Pattern styles (ADR 0029), wrong payloads: 0

| Style / dark coverage / finders | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| concentric / dark 1050 / finders patterned | 66 | 66 | 69 | 72 |
| concentric / dark 1050 / finders solid | 71 | 71 | 71 | 72 |
| concentric / dark 800 / finders patterned | 61 | 61 | 61 | 72 |
| concentric / dark 800 / finders solid | 61 | 61 | 61 | 72 |
| concentric / dark 900 / finders patterned | 64 | 64 | 65 | 72 |
| concentric / dark 900 / finders solid | 68 | 68 | 68 | 72 |
| halftone / dark 1050 / finders patterned | 72 | 72 | 72 | 72 |
| halftone / dark 1050 / finders solid | 72 | 72 | 72 | 72 |
| halftone / dark 800 / finders patterned | 67 | 67 | 68 | 72 |
| halftone / dark 800 / finders solid | 69 | 69 | 69 | 72 |
| halftone / dark 900 / finders patterned | 72 | 72 | 72 | 72 |
| halftone / dark 900 / finders solid | 72 | 72 | 72 | 72 |
| mandala / dark 1050 / finders patterned | 66 | 66 | 71 | 72 |
| mandala / dark 1050 / finders solid | 71 | 71 | 71 | 72 |
| mandala / dark 800 / finders patterned | 61 | 61 | 61 | 72 |
| mandala / dark 800 / finders solid | 63 | 63 | 63 | 72 |
| mandala / dark 900 / finders patterned | 67 | 67 | 67 | 72 |
| mandala / dark 900 / finders solid | 69 | 69 | 69 | 72 |
| op art / dark 1050 / finders patterned | 64 | 64 | 68 | 72 |
| op art / dark 1050 / finders solid | 69 | 69 | 71 | 72 |
| op art / dark 800 / finders patterned | 57 | 57 | 59 | 72 |
| op art / dark 800 / finders solid | 59 | 59 | 59 | 72 |
| op art / dark 900 / finders patterned | 61 | 61 | 64 | 72 |
| op art / dark 900 / finders solid | 65 | 65 | 65 | 72 |
| rosette / dark 1050 / finders patterned | 65 | 65 | 69 | 72 |
| rosette / dark 1050 / finders solid | 69 | 69 | 71 | 72 |
| rosette / dark 800 / finders patterned | 59 | 59 | 59 | 72 |
| rosette / dark 800 / finders solid | 61 | 62 | 62 | 72 |
| rosette / dark 900 / finders patterned | 63 | 63 | 63 | 72 |
| rosette / dark 900 / finders solid | 68 | 68 | 68 | 72 |
| spiral / dark 1050 / finders patterned | 66 | 66 | 69 | 72 |
| spiral / dark 1050 / finders solid | 69 | 69 | 70 | 72 |
| spiral / dark 800 / finders patterned | 59 | 59 | 59 | 72 |
| spiral / dark 800 / finders solid | 63 | 63 | 63 | 72 |
| spiral / dark 900 / finders patterned | 65 | 65 | 65 | 72 |
| spiral / dark 900 / finders solid | 68 | 68 | 68 | 72 |
| wave lines / dark 1050 / finders patterned | 65 | 65 | 72 | 72 |
| wave lines / dark 1050 / finders solid | 72 | 72 | 72 | 72 |
| wave lines / dark 800 / finders patterned | 60 | 60 | 60 | 72 |
| wave lines / dark 800 / finders solid | 63 | 63 | 63 | 72 |
| wave lines / dark 900 / finders patterned | 67 | 67 | 68 | 72 |
| wave lines / dark 900 / finders solid | 67 | 67 | 67 | 72 |

| Style / pitch | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| concentric / pitch 250 thousandths | 136 | 136 | 138 | 144 |
| concentric / pitch 333 thousandths | 132 | 132 | 133 | 144 |
| concentric / pitch 500 thousandths | 123 | 123 | 124 | 144 |
| halftone / pitch 250 thousandths | 144 | 144 | 144 | 144 |
| halftone / pitch 333 thousandths | 144 | 144 | 144 | 144 |
| halftone / pitch 500 thousandths | 136 | 136 | 137 | 144 |
| mandala / pitch 250 thousandths | 137 | 137 | 138 | 144 |
| mandala / pitch 333 thousandths | 135 | 135 | 137 | 144 |
| mandala / pitch 500 thousandths | 125 | 125 | 127 | 144 |
| op art / pitch 250 thousandths | 130 | 130 | 136 | 144 |
| op art / pitch 333 thousandths | 125 | 125 | 127 | 144 |
| op art / pitch 500 thousandths | 120 | 120 | 123 | 144 |
| rosette / pitch 250 thousandths | 136 | 136 | 137 | 144 |
| rosette / pitch 333 thousandths | 129 | 130 | 133 | 144 |
| rosette / pitch 500 thousandths | 120 | 120 | 122 | 144 |
| spiral / pitch 250 thousandths | 136 | 136 | 136 | 144 |
| spiral / pitch 333 thousandths | 132 | 132 | 134 | 144 |
| spiral / pitch 500 thousandths | 122 | 122 | 124 | 144 |
| wave lines / pitch 250 thousandths | 135 | 135 | 137 | 144 |
| wave lines / pitch 333 thousandths | 133 | 133 | 135 | 144 |
| wave lines / pitch 500 thousandths | 126 | 126 | 130 | 144 |

| Style / outline | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| concentric / circle | 129 | 129 | 131 | 144 |
| concentric / heart | 144 | 144 | 144 | 144 |
| concentric / square | 118 | 118 | 120 | 144 |
| halftone / circle | 141 | 141 | 141 | 144 |
| halftone / heart | 144 | 144 | 144 | 144 |
| halftone / square | 139 | 139 | 140 | 144 |
| mandala / circle | 133 | 133 | 134 | 144 |
| mandala / heart | 144 | 144 | 144 | 144 |
| mandala / square | 120 | 120 | 124 | 144 |
| op art / circle | 122 | 122 | 129 | 144 |
| op art / heart | 144 | 144 | 144 | 144 |
| op art / square | 109 | 109 | 113 | 144 |
| rosette / circle | 126 | 126 | 129 | 144 |
| rosette / heart | 143 | 144 | 144 | 144 |
| rosette / square | 116 | 116 | 119 | 144 |
| spiral / circle | 131 | 131 | 134 | 144 |
| spiral / heart | 144 | 144 | 144 | 144 |
| spiral / square | 115 | 115 | 116 | 144 |
| wave lines / circle | 132 | 132 | 133 | 144 |
| wave lines / heart | 144 | 144 | 144 | 144 |
| wave lines / square | 118 | 118 | 125 | 144 |

## Envelope candidates

The candidates for the safe envelope at 4, 6 and 8 pixels per module,
with the same outlines, pages and conditions: 72 images per row, 8
minutes 1 second. Pitches are in units of 1/1024 module (256 is 1/4).

Envelope candidates (ADR 0029), wrong payloads: 0

| Style / pitch (units) / dark / finders | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| concentric / pitch 256 / dark 1000 / finders patterned | 66 | 66 | 71 | 72 |
| concentric / pitch 256 / dark 1000 / finders solid | 71 | 71 | 72 | 72 |
| concentric / pitch 256 / dark 1050 / finders patterned | 66 | 66 | 70 | 72 |
| concentric / pitch 256 / dark 1050 / finders solid | 71 | 71 | 71 | 72 |
| halftone / pitch 256 / dark 1000 / finders patterned | 71 | 71 | 72 | 72 |
| halftone / pitch 256 / dark 1000 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 256 / dark 1050 / finders patterned | 70 | 70 | 72 | 72 |
| halftone / pitch 256 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 256 / dark 900 / finders patterned | 71 | 71 | 72 | 72 |
| halftone / pitch 256 / dark 900 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 341 / dark 1000 / finders patterned | 70 | 70 | 71 | 72 |
| halftone / pitch 341 / dark 1000 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 341 / dark 1050 / finders patterned | 71 | 71 | 72 | 72 |
| halftone / pitch 341 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 341 / dark 900 / finders patterned | 71 | 71 | 72 | 72 |
| halftone / pitch 341 / dark 900 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 512 / dark 1000 / finders patterned | 69 | 69 | 72 | 72 |
| halftone / pitch 512 / dark 1000 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 512 / dark 1050 / finders patterned | 68 | 68 | 72 | 72 |
| halftone / pitch 512 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |
| halftone / pitch 512 / dark 900 / finders patterned | 67 | 67 | 72 | 72 |
| halftone / pitch 512 / dark 900 / finders solid | 71 | 71 | 72 | 72 |
| mandala / pitch 256 / dark 1000 / finders patterned | 67 | 67 | 72 | 72 |
| mandala / pitch 256 / dark 1000 / finders solid | 71 | 71 | 71 | 72 |
| mandala / pitch 256 / dark 1050 / finders patterned | 66 | 66 | 72 | 72 |
| mandala / pitch 256 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |
| op art / pitch 256 / dark 1000 / finders patterned | 66 | 66 | 70 | 72 |
| op art / pitch 256 / dark 1000 / finders solid | 71 | 71 | 72 | 72 |
| op art / pitch 256 / dark 1050 / finders patterned | 65 | 65 | 71 | 72 |
| op art / pitch 256 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |
| rosette / pitch 256 / dark 1000 / finders patterned | 64 | 64 | 71 | 72 |
| rosette / pitch 256 / dark 1000 / finders solid | 71 | 71 | 71 | 72 |
| rosette / pitch 256 / dark 1050 / finders patterned | 66 | 66 | 71 | 72 |
| rosette / pitch 256 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |
| spiral / pitch 256 / dark 1000 / finders patterned | 65 | 65 | 70 | 72 |
| spiral / pitch 256 / dark 1000 / finders solid | 71 | 71 | 72 | 72 |
| spiral / pitch 256 / dark 1050 / finders patterned | 64 | 64 | 71 | 72 |
| spiral / pitch 256 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |
| wave lines / pitch 256 / dark 1000 / finders patterned | 70 | 70 | 72 | 72 |
| wave lines / pitch 256 / dark 1000 / finders solid | 71 | 71 | 71 | 72 |
| wave lines / pitch 256 / dark 1050 / finders patterned | 68 | 68 | 71 | 72 |
| wave lines / pitch 256 / dark 1050 / finders solid | 72 | 72 | 72 | 72 |

Plain square modules on the same images (2.7 seconds):

| Style / pitch (units) / dark / finders | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| none / pitch 256 / dark 1050 / finders solid | 71 | 71 | 72 | 72 |

Line styles at a pitch of 1/4 with dark coverage 1 or more and solid
finders read 71 or 72 of 72 with zxing-cpp, as the plain code does (71).
Patterned finders cost line styles 1 to 7 reads with zxing-cpp; the
second chance wins most of them back. Halftone dots with solid finders
read 71 of 72 at every candidate, as the plain code does; with patterned
finders they read 70 or 71 up to a pitch of 1/3 and 67 to 69 at 1/2.

## Pitch under noise

Dark coverage 1.05 and solid finders only, 6 pixels per module, 504
images, 1 minute 20 seconds:

| Style / pitch | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| concentric / pitch 250 thousandths | 24 | 24 | 24 | 24 |
| concentric / pitch 333 thousandths | 23 | 23 | 23 | 24 |
| concentric / pitch 500 thousandths | 22 | 22 | 23 | 24 |
| halftone / pitch 250 thousandths | 24 | 24 | 24 | 24 |
| halftone / pitch 333 thousandths | 24 | 24 | 24 | 24 |
| halftone / pitch 500 thousandths | 24 | 24 | 24 | 24 |
| mandala / pitch 250 thousandths | 24 | 24 | 24 | 24 |
| mandala / pitch 333 thousandths | 24 | 24 | 24 | 24 |
| mandala / pitch 500 thousandths | 23 | 23 | 23 | 24 |
| op art / pitch 250 thousandths | 24 | 24 | 24 | 24 |
| op art / pitch 333 thousandths | 23 | 23 | 24 | 24 |
| op art / pitch 500 thousandths | 22 | 22 | 23 | 24 |
| rosette / pitch 250 thousandths | 24 | 24 | 24 | 24 |
| rosette / pitch 333 thousandths | 24 | 24 | 24 | 24 |
| rosette / pitch 500 thousandths | 22 | 22 | 23 | 24 |
| spiral / pitch 250 thousandths | 24 | 24 | 24 | 24 |
| spiral / pitch 333 thousandths | 23 | 23 | 24 | 24 |
| spiral / pitch 500 thousandths | 22 | 22 | 23 | 24 |
| wave lines / pitch 250 thousandths | 24 | 24 | 24 | 24 |
| wave lines / pitch 333 thousandths | 24 | 24 | 24 | 24 |
| wave lines / pitch 500 thousandths | 24 | 24 | 24 | 24 |

Every condition read 6 of 6 for every style and pitch except these, all
under noise:

| Style / condition / pitch | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| concentric / noise / pitch 333 | 5 | 5 | 5 | 6 |
| concentric / noise / pitch 500 | 4 | 4 | 5 | 6 |
| mandala / noise / pitch 500 | 5 | 5 | 5 | 6 |
| op art / noise / pitch 333 | 5 | 5 | 6 | 6 |
| op art / noise / pitch 500 | 4 | 4 | 5 | 6 |
| rosette / noise / pitch 500 | 4 | 4 | 5 | 6 |
| spiral / noise / pitch 333 | 5 | 5 | 6 | 6 |
| spiral / noise / pitch 500 | 4 | 4 | 5 | 6 |

## Sizes

Build time (mean of five builds) and path IR and SVG sizes for
`https://example.com/sizes` at versions 2, 10 and 25, dark coverage 1.05,
solid finders. Pitch 256 (1/4 module) is the default of `QrPattern`.

| Style | version | pitch | build ms | path IR bytes | SVG bytes |
|---|---|---|---|---|---|
| squares | 2 | - | 0.11 | 3856 | 2645 |
| spiral | 2 | 256 | 2.92 | 111488 | 95290 |
| spiral | 2 | 341 | 2.16 | 85532 | 73126 |
| concentric | 2 | 256 | 2.70 | 112216 | 95730 |
| concentric | 2 | 341 | 2.06 | 86372 | 73790 |
| wave lines | 2 | 256 | 1.70 | 133880 | 113375 |
| wave lines | 2 | 341 | 1.30 | 103016 | 87144 |
| rosette | 2 | 256 | 6.00 | 152656 | 128366 |
| rosette | 2 | 341 | 4.56 | 117224 | 98476 |
| mandala | 2 | 256 | 4.44 | 171172 | 145426 |
| mandala | 2 | 341 | 3.34 | 130552 | 110717 |
| op art | 2 | 256 | 3.04 | 146396 | 122763 |
| op art | 2 | 341 | 2.33 | 113020 | 94847 |
| halftone | 2 | 256 | 0.39 | 517872 | 396696 |
| halftone | 2 | 512 | 0.11 | 140700 | 113687 |
| squares | 10 | - | 0.13 | 22996 | 14922 |
| spiral | 10 | 256 | 11.27 | 650236 | 561424 |
| spiral | 10 | 341 | 8.43 | 505248 | 434662 |
| concentric | 10 | 256 | 10.56 | 650808 | 561487 |
| concentric | 10 | 341 | 7.98 | 505708 | 434801 |
| wave lines | 10 | 256 | 6.40 | 927888 | 786592 |
| wave lines | 10 | 341 | 4.89 | 719104 | 609888 |
| rosette | 10 | 256 | 22.18 | 741652 | 637692 |
| rosette | 10 | 341 | 16.77 | 574984 | 493055 |
| mandala | 10 | 256 | 17.57 | 886600 | 775061 |
| mandala | 10 | 341 | 13.26 | 681336 | 595086 |
| op art | 10 | 256 | 11.20 | 1009404 | 848768 |
| op art | 10 | 341 | 8.80 | 783072 | 658246 |
| halftone | 10 | 256 | 2.14 | 3579392 | 2717284 |
| halftone | 10 | 512 | 0.60 | 973092 | 779696 |
| squares | 25 | - | 0.54 | 99876 | 63801 |
| spiral | 25 | 256 | 43.73 | 2692504 | 2333645 |
| spiral | 25 | 341 | 32.52 | 2111016 | 1821068 |
| concentric | 25 | 256 | 39.50 | 2690860 | 2330576 |
| concentric | 25 | 341 | 29.87 | 2111464 | 1820978 |
| wave lines | 25 | 256 | 23.66 | 4099408 | 3483657 |
| wave lines | 25 | 341 | 18.12 | 3158100 | 2680817 |
| rosette | 25 | 256 | 80.68 | 2814432 | 2431357 |
| rosette | 25 | 341 | 61.07 | 2196276 | 1890201 |
| mandala | 25 | 256 | 63.50 | 3396144 | 2992286 |
| mandala | 25 | 341 | 48.11 | 2632680 | 2314309 |
| op art | 25 | 256 | 41.21 | 4525060 | 3802522 |
| op art | 25 | 341 | 31.59 | 3508572 | 2948315 |
| halftone | 25 | 256 | 9.01 | 15606752 | 11777784 |
| halftone | 25 | 512 | 2.45 | 4305768 | 3421617 |

At the default pitch the line styles stay under 1.01 MB of path IR at
version 10 and under 4.6 MB at version 25. Halftone dots grow with the
inverse square of the pitch: at 1/4 a version 25 code is 15.6 MB of path
IR and 11.8 MB of SVG, against 4.3 MB and 3.4 MB at 1/2. Cutting ribbon
sides at cells left free (see the last section) made line styles about
a third slower to build (spiral at version 10 and pitch 1/4: 8.3 ms
before, 11.3 ms after) and left the sizes within 1 percent.

## Random looks

`dart run tool/random_eval.dart` (1 minute 46 seconds), 1000 seeds per
mode as in `random-0027.md`:

| Mode | Inside the envelope with an ok verdict | Read back | Wrong payloads | Mean time per look | Looks with a pattern | Of those read back |
|---|---|---|---|---|---|---|
| scannable | 1000 / 1000 | 1000 | 0 | 41.4 ms | 536 | 536 |
| anything | 34 / 1000 | 789 | 0 | 31.8 ms | 480 | 365 |

Re-rolls in the scannable mode: 0 for 737 looks, 1 for 193, 2 for 52, 3
for 10, 4 for 7 and 5 for 1.

## Reader hang found by the sweep

The first full sweep never finished: after 4 hours zxing-cpp v3.1.1 was
still inside `QRCode::SampleQR` on image 1794 (mandala, pitch 1/4, dark
0.9, solid finders, heart outline, light page, box blur 1, 1650 by 1650
pixels). The detector had paired two finder patterns at the same point,
so `TraceLine` walked from a point to itself: the direction is 0/0, on
arm64 the integer cursor ends at (0, 0) with direction (0, 0), and the
loop that backs up to an edge never ends. The quail reader calls the same
code, so a camera frame like this one stopped the scanner.

The vendored zxing-cpp now carries a patch with two guards (a finder set whose
centres coincide is skipped, and `TraceLine` refuses a zero direction).
The same image then decodes in under 10 ms. `ZxingPatches` in the
native tests builds such a finder set on a version 3 code; without the
patch it hangs in the same state.

## Ribbons spilling into free cells

The gallery's scannability badges then showed patterned codes with a
seamless outline as risky: the analyzer measured a margin of 0.88 module
around the finders instead of 1. A ribbon side, half a ribbon wide from
its centre line, reached up to about 0.13 module past the edge of its cell
into cells the pattern must leave free (the quiet zone, the guard of a
seamless fit, logo modules, solid finders). Ribbon sides and dots now
stop at that edge; with the clamp switched off, the new native test
`Patterns.RibbonsAndDotsStayOutOfTheQuietZone` finds 97 to 388 inked
quiet zone pixels per style at 8 pixels per module. Every table above was
measured after the fix; a spiral in a seamless circle now gets the same
analyzer verdict as plain modules (ok, 50 at 150 logical pixels and a
device pixel ratio of 2).

