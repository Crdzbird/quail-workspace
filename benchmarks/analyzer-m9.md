# Scannability analyzer and safe envelope (M9)

Recorded 2026-11-20. Machine: Apple M3 Max. Build: `quail/native_test`,
Homebrew clang 23.1.4, Release (`-O3`). Tools: `analyzer_eval` and
`quail/tool/calibrate_analyzer.py` (ADR 0022). Every case is generated from
its seed and index; nothing is stored.

## Cost

`QrAnalyzer.analyze` with prebuilt geometry, p50 of 21 runs through the
Dart bindings: 1.7 ms at version 2, 6.8 ms at version 10, 81 ms at version
25 and 53 ms at version 40. Version 25 costing more than 40 is not yet
explained.

## Binary size (ADR 0011)

`libquail.so` from the gallery APK, built locally with NDK 30 for this
branch and for main (60d0492), checked by `tool/check_android_so.sh`:

| ABI | Reader, main | Reader, M9 | Generator only, main | Generator only, M9 | Generator budget |
|---|---|---|---|---|---|
| arm64-v8a | 563,584 | 580,456 | 188,264 | 205,136 | 229,376 |
| armeabi-v7a | 535,684 | 554,580 | 170,256 | 189,168 | 212,992 |
| x86_64 | 621,240 | 641,216 | 201,192 | 221,168 | 245,760 |

The analyzer adds 16,872 to 19,976 bytes per ABI. CI builds with NDK
r28c, where main's generator-only arm64 library is 184,936 bytes; with the
same addition it would be about 201,800, 88% of the budget.

## Suites

- Random suite (`analyzer_eval <seed> 2000`): random module shapes and
  scales (0.3 to 1), timing, finder and alignment shapes (drawn as data
  included, rounded radii up to 3 modules), quiet zones 0 to 4, every
  silhouette on 40% of the codes, stand-in logos on 30% (from small to
  past the error correction capacity), versions 1 to 40 at every level, a
  dark page on 20%.
- Envelope suite (`analyzer_eval <seed> 1000 envelope`): the same
  generator, keeping only styles inside the safe envelope.
- Plain codes (`analyzer_eval 13 300 baseline`): the default style; they
  set each check's ideal.

Each code is rendered at 4 pixels per module with ink 30 on paper 225 on
a page, then read by zxing-cpp v3.1.1 twice: clean, and after a simulated
capture (box blur of radius 1, noise of 12 levels). Ground truth is "read
both ways", so ok means readable from near and far.

| Suite | Codes | zxing-cpp clean | zxing-cpp captured | quail captured | quail with second chance |
|---|---|---|---|---|---|
| Random, seed 11 | 2000 | 1260 | 1009 | 1009 | 1288 |
| Random, seed 12 | 2000 | 1262 | 1009 | 1009 | 1285 |
| Envelope, seed 21 | 1000 | 1000 | 999 | 999 | |
| Envelope, seed 22 | 1000 | 1000 | 998 | 998 | |
| Plain, seed 13 | 300 | 300 | 300 | 300 | |

The quail reader without its second chance reads exactly what zxing-cpp
reads, as expected from the shared decoder.

## Calibration

Thresholds were chosen on the random suite seed 11 plus the envelope suite
seed 21, and the rates are reported on seeds 12 and 22, which played no
part in choosing them. Warn thresholds start just inside fail and tighten
towards ideal until at most 1% of the codes called ok are not read.

| Check | Unit | Ideal | Warn | Fail | How |
|---|---|---|---|---|---|
| codewords | permille of block capacity | 0 | 500 | 1001 | policy: ADR 0015 budget, capacity |
| finders | permille of a module | 275 | 885 | never | ideal from plain codes, warn calibrated |
| timing | permille of a module | 250 | 1000 | never | calibrated: no predictive value |
| alignment | permille of a module | 363 | 800 | 801 | calibrated |
| format | wrong modules | 0 | 3 | 4 | warn calibrated, fail past BCH repair |
| quiet zone | permille of a module | 4000 | 1000 | never | policy |
| ink | permille of the cell | 1000 | 473 | 118 | calibrated |
| contrast | WCAG ratio | 4.5 | 3 | 1.5 | contrast sweep below |
| module pixels | device pixels | 4 | 3 | 0.75 | module size sweep below, policy fail |

"never" means the check only warns: in the data a code past any finite
value was still read. The quiet zone never fails alone because the page
around a code can supply the margin the drawing lacks.

## False positive and false negative rates

A false positive is a code the analyzer calls ok that zxing-cpp does not
read both ways; a false negative is one it calls failing that zxing-cpp
reads both ways. Codes called risky are counted apart.

| Set | Codes | ok | not read among ok | risky | read among risky | failing | read among failing |
|---|---|---|---|---|---|---|---|
| Calibration (11 + 21) | 3000 | 1300 | 12 (0.9%) | 1308 | 604 | 392 | 8 (2.0%) |
| Held out (12 + 22) | 3000 | 1329 | 17 (1.3%) | 1282 | 582 | 389 | 9 (2.3%) |
| Held out random only (12) | 2000 | 442 | 16 (3.6%) | 1169 | 470 | 389 | 9 (2.3%) |
| Held out envelope only (22) | 1000 | 887 | 1 (0.1%) | 113 | 112 | 0 | |

On the held-out random suite, with clean reads alone as truth, 9 of 1329
ok codes are not read and 82 of 389 failing codes are read: blur closes
small gaps and opens others, so the analyzer measures both a sharp and a
blurred image and keeps the worse value.

The envelope suite: 887 of 1000 codes are ok and 113 risky. The risky ones
are square finder frames with circle balls (the diagonals of a circle ball
leave a wide light ring) and low-ink shapes (diamonds, 0.8 dots); they
decode in the suite, so they stay inside the envelope, and the analyzer
keeps its warning.

## Safe envelope

| Render | Codes | zxing-cpp | Note |
|---|---|---|---|
| 4 px, clean | 2000 (seeds 21, 22) | 2000 | guarantee |
| 4 px, captured | 2000 | 1997 | capture noise |
| 3 px, clean | 1500 (seed 3) | 1500 | guarantee |
| 2 px, clean | 1500 (seed 3) | 1486 | 13 of 14 misses are diamond modules |
| 1 px, clean | 300 (seed 31) | 287 | |

The CI test `Envelope.EveryStyleInsideDecodes` renders 120 envelope
styles (seed 7) at 3 and 4 pixels per module and requires zxing-cpp and
the quail reader without the second chance to read all 240 images.

Bounds that the data moved:

- Rounded finder frames with corner radii of 2 modules and more failed in
  48 of 821 cases; under 2 modules in 0 of 234. The envelope allows radii
  up to 1.5 modules.
- Circle finder frames failed in 6 of 348 cases with circle balls and
  often with square balls; they are outside.
- Diamond finder balls read in 2% to 50% of captures depending on the
  frame, drawn-as-data balls in about 40%; both are outside.
- At 2 pixels per module diamond modules fail clean; the envelope minimum
  is 3 pixels.

## Contrast sweep

120 envelope codes (seed 4) at 4 pixels per module, ink darkened to each
WCAG ratio against paper 225:

| Contrast | Ink level | Clean | Captured |
|---|---|---|---|
| 1.5 | 185 | 110/120 | 50/120 |
| 2.0 | 159 | 117/120 | 113/120 |
| 2.5 | 142 | 119/120 | 114/120 |
| 3.0 | 128 | 120/120 | 118/120 |
| 3.5 | 117 | 120/120 | 119/120 |
| 4.5 | 100 | 120/120 | 120/120 |
| 7.0 | 71 | 120/120 | 120/120 |

The envelope minimum stays at 3 (WCAG non-text contrast): every clean
render reads there.

## Module size sweep

Plain codes (seed 32, 300 each) read clean at 1 and at 2 pixels per module
(300 of 300 each); envelope codes at 1 pixel 287 of 300. Below one pixel a
module cannot be drawn, so the analyzer fails a code under 0.75 pixels and
warns under the envelope's 3.
