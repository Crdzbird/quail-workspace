# Improvement phases, December 2026

Results of [the plan](../docs/improvement-plan-2026-12.md). "Before" is
0.0.15-dev.0 (`c259bf9`). Both versions were built with Apple clang at `-O3`
on an M3 Max and timed by the same program, `core_bench`, through the C ABI.
Each number is the median of at least 20 calls. Other work was running on
the machine, so read the ratios rather than the last digit.

## Output

`core_digest` prints the same 120 digests before and after: 2,560 symbols,
and the path IR, SVG, PDF, raster and analysis of 80 styles at four versions.
The committed goldens pass unedited, and a million payloads still match the
Nayuki encoder. Mask scores are compared with the old run-by-run scoring at
every version (`penalty_test.cpp`).

## Generator (phase 2)

| Case | Before | After | Times faster |
|---|---|---|---|
| encode/v3 | 54.6 us | 11.6 us | 4.7 |
| encode/v10 | 260 us | 26.1 us | 10.0 |
| encode/v40 | 3.9 ms | 270 us | 14.6 |
| raster8/square/v3 | 1.3 ms | 90.8 us | 13.9 |
| raster8/square/v10 | 4.3 ms | 231 us | 18.7 |
| raster8/square/v40 | 36.6 ms | 1.6 ms | 22.3 |
| raster8/circle/v3 | 1.7 ms | 283 us | 5.9 |
| raster8/circle/v10 | 6.8 ms | 1.0 ms | 6.6 |
| raster8/circle/v40 | 64.5 ms | 10.4 ms | 6.2 |
| raster8/liquid/v3 | 1.4 ms | 208 us | 6.7 |
| raster8/liquid/v10 | 5.5 ms | 647 us | 8.5 |
| raster8/liquid/v40 | 48.5 ms | 5.9 ms | 8.2 |
| raster8/rosette/v3 | 2.3 ms | 358 us | 6.4 |
| raster8/rosette/v10 | 8.4 ms | 1.8 ms | 4.7 |
| raster8/rosette/v40 | 79.0 ms | 18.0 ms | 4.4 |
| analyze/square/v3 | 2.0 ms | 237 us | 8.4 |
| analyze/square/v10 | 6.5 ms | 548 us | 11.9 |
| analyze/square/v40 | 58.1 ms | 3.8 ms | 15.2 |
| analyze/circle/v3 | 2.4 ms | 434 us | 5.6 |
| analyze/circle/v10 | 9.1 ms | 1.4 ms | 6.7 |
| analyze/circle/v40 | 83.8 ms | 12.6 ms | 6.7 |
| analyze/rosette/v3 | 2.9 ms | 514 us | 5.7 |
| analyze/rosette/v10 | 10.9 ms | 2.1 ms | 5.3 |
| analyze/rosette/v40 | 98.9 ms | 21.1 ms | 4.7 |
| svg/square/v3 | 13.9 us | 9.0 us | 1.5 |
| svg/square/v10 | 50.8 us | 33.6 us | 1.5 |
| svg/square/v40 | 522 us | 346 us | 1.5 |
| svg/circle/v3 | 116 us | 48.4 us | 2.4 |
| svg/circle/v10 | 506 us | 204 us | 2.5 |
| svg/circle/v40 | 5.4 ms | 2.3 ms | 2.4 |
| geometry/square/v3 | 36.6 us | 21.8 us | 1.7 |
| geometry/square/v10 | 122 us | 72.8 us | 1.7 |
| geometry/square/v40 | 1.3 ms | 707 us | 1.8 |
| geometry/circle/v3 | 24.6 us | 19.5 us | 1.3 |
| geometry/circle/v10 | 92.8 us | 73.8 us | 1.3 |
| geometry/circle/v40 | 880 us | 737 us | 1.2 |
| geometry/liquid/v3 | 39.7 us | 24.5 us | 1.6 |
| geometry/liquid/v10 | 134 us | 83.1 us | 1.6 |
| geometry/liquid/v40 | 1.5 ms | 839 us | 1.8 |
| geometry/chain/v3 | 31.8 us | 28.1 us | 1.1 |
| geometry/chain/v10 | 122 us | 113 us | 1.1 |
| geometry/chain/v40 | 1.2 ms | 1.2 ms | 1.0 |
| geometry/spiral/v3 | 968 us | 310 us | 3.1 |
| geometry/spiral/v10 | 3.0 ms | 1.1 ms | 2.7 |
| geometry/spiral/v40 | 23.6 ms | 11.3 ms | 2.1 |
| geometry/rosette/v3 | 2.1 ms | 1.1 ms | 1.9 |
| geometry/rosette/v10 | 6.1 ms | 3.5 ms | 1.7 |
| geometry/rosette/v40 | 46.7 ms | 29.1 ms | 1.6 |
| geometry/opart/v3 | 1000 us | 528 us | 1.9 |
| geometry/opart/v10 | 3.0 ms | 1.8 ms | 1.6 |
| geometry/opart/v40 | 22.7 ms | 15.8 ms | 1.4 |
| geometry/halftone/v3 | 54.0 us | 51.2 us | 1.1 |
| geometry/halftone/v10 | 206 us | 188 us | 1.1 |
| geometry/halftone/v40 | 1.8 ms | 1.8 ms | 1.0 |

The plan asked for half the time on every case. Encoding, rasterizing,
analysis and curved SVG pass that; geometry does not: patterns take 1.4 to
3.1 times less and circles, chains and halftone dots barely change. What is
left there is branching on random modules, 20 to 60 microseconds at everyday
sizes, and making it branch-free would cost more code than it saves time.

What made the difference:

- Mask choice: rows and columns are bits, so the penalties of a line are a
  few shifts and population counts instead of a walk over its runs.
- Reed-Solomon: one table of generator multiples per symbol replaces
  bit-by-bit field products.
- Segmentation runs only for the version groups that are tried.
- Rasterizer: a row of samples is a row of bits. Crossings toggle one bit
  and a prefix XOR fills between them, so nothing is sorted; rows that
  repeat are copied.
- Analyzer: block and blur sums per row, module roles worked out once, and
  the quiet zone looked for around the finders only.

## Reader (phase 3)

| Case, 1280 x 720 | Before | After | Times faster |
|---|---|---|---|
| read/clean-720p | 545 us | 372 us | 1.5 |
| read/noisy-720p | 2.0 ms | 2.0 ms | 1.0 |
| read/no-code-720p | 4.6 ms | 4.6 ms | 1.0 |
| read/no-code-second-chance-720p | 59.5 ms | 16.1 ms | 3.7 |
| measure/720p | 458 us | 333 us | 1.4 |

The second chance reads styled codes zxing-cpp misses, and it runs on every
camera frame where nothing was found, so its cost is the latency and the
battery use of a scanner that is looking for a code. The empty frame here is
pure noise, its worst case: hundreds of thousands of specks.

The plan asked for a quarter of the time; this case takes 27 percent of it.
Without zxing-cpp's own 4.6 ms, which quail does not control, the second
chance went from 54.8 to 11.4 ms.

`reader_eval` on the 693 images of the generated corpus decodes the same 649
of 663 codes before and after, with no wrong payload and nothing read in the
30 images without a code.

What made the difference:

- One sliding window gives the binary image and its inverse, with integer
  comparisons instead of an integral image and doubles.
- Dark regions are labelled by runs, found 64 pixels at a time, instead of
  pixel by pixel.
- Alignment patterns are searched for only once finder patterns line up.

## On a simulator and an emulator (phase 5)

`quail_gallery/integration_test/version_bench_test.dart` times the public
Dart API. The same file ran in the 0.0.15-dev.0 gallery and in this one, on
an iPhone 18 Pro simulator (iOS 27.2) and an Android 16 emulator (API 36,
arm64), both on the M3 Max. These are debug builds: the native code is
optimized as in release, the Dart around it is not. No physical phone was
measured.

| Task | iOS before | iOS after | Times faster | Android before | Android after | Times faster |
|---|---|---|---|---|---|---|
| Encode a link | 69 us | 17 us | 4.1 | 60 us | 14 us | 4.3 |
| Encode 2,080 letters | 3.9 ms | 330 us | 11.7 | 3.7 ms | 283 us | 12.9 |
| Geometry, dots | 73 us | 52 us | 1.4 | 64 us | 57 us | 1.1 |
| Geometry, rosette pattern | 8.0 ms | 4.6 ms | 1.7 | 8.3 ms | 4.6 ms | 1.8 |
| SVG, dots | 165 us | 94 us | 1.8 | 145 us | 64 us | 2.3 |
| Pixels, 8 per module | 1.9 ms | 367 us | 5.1 | 3.0 ms | 317 us | 9.6 |
| Scannability analysis | 2.9 ms | 569 us | 5.1 | 3.8 ms | 508 us | 7.5 |
| Random scannable look | 73.6 ms | 12.4 ms | 5.9 | 95.5 ms | 12.1 ms | 7.9 |
| 720p frame without a code, `balanced` | 1.4 ms | 1.1 ms | 1.2 | 1.3 ms | 1.0 ms | 1.2 |
| 720p frame without a code, `styled` | 31.3 ms | 4.3 ms | 7.4 | 44.8 ms | 4.7 ms | 9.6 |

The two that people notice: a random look no longer blocks for a tenth of a
second, and a scanner set to read styled codes spends 4 to 5 ms on a frame
without a code instead of 31 to 45, well inside the 33 ms a camera gives it.
