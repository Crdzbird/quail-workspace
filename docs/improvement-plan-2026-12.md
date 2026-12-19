# Improvement plan, December 2026

What was measured in quail 0.0.15-dev.0 (commit `c259bf9`), what is slow or
hard to maintain, and the phases that change it. Every number here comes
from `core_bench` (`quail/native_test/bench/core_bench.cpp`), which times
the core through its C ABI on an Apple M3 Max. Each phase ends in its own
pull request, merged only when `tool/verify.sh` passes.

## Rules for every phase

- Output does not change. `core_digest` prints a digest of every symbol,
  path IR, SVG, PDF, raster and analysis over 2,560 payloads and 80 styles;
  the text must be the same before and after. The committed goldens must
  pass unedited.
- The reader may not read less. `reader_eval` on the generated corpus (693
  images) must decode at least the same images with no wrong payload.
- The public Dart API and the C ABI major version stay.
- Integer geometry stays integer, so every platform keeps the same bytes
  (ADR 0005, ADR 0006, ADR 0007).

## What the analysis found

### Latency and speed

| Where | Today (p50) | Cause |
|---|---|---|
| Camera frame without a code, second chance on | 61.7 ms | four full passes over the frame: an integral image of doubles per pixel, a union-find over every pixel and two binarizations, each twice for the inverted image |
| Camera frame without a code, second chance off | 4.5 ms | zxing-cpp itself |
| Frame quality, 720p | 0.45 ms | a pixel format switch per sample |
| Analyzer, version 40 squares | 67.5 ms | a raster at 8 pixels per module, then blurs, a binarization with two divisions per pixel and a full scan for the quiet zone |
| Analyzer, version 3 squares | 1.9 ms | the same |
| Raster at 8 pixels per module, version 40 circles | 64.9 ms | one byte written and summed per subsample, 16 per pixel |
| Rosette pattern, version 10 | 5.9 ms | every sample solves its curve again, and a Newton square root starts from the value itself |
| Encode, version 40 | 3.7 ms | eight masks applied and removed one byte at a time, scored by runs over bytes |
| Encode, short URL | 0.06 ms | the text is segmented for all three version groups, Galois field products are computed bit by bit |
| SVG, version 40 circles | 5.3 ms | a new string per number |

### Maintainability

- There was no pipeline: since CI was removed the checks lived only in the
  deleted workflow file.
- Tool versions were written in four places (scripts, THIRD_PARTY.md, the
  zxing-cpp manifest, `Version.h`).
- quail carried three workarounds for zxing-cpp 3.1.1: a replacement for
  `EscapeNonGraphical`, a separate static library to rename the original,
  and a force-included header.
- The index of a module in a square grid is written out with casts in 14
  C++ files.
- Four C++ files are longer than 400 lines and mix several jobs:
  `pattern_styles.cpp`, `builder.cpp`, `analyzer.cpp`, `silhouette.cpp`.
- There is no document that explains how the packages and the core fit
  together; the README is a milestone diary.
- The M0 spike is still in the library and in the C ABI.

### Versions

| What | Was | Now |
|---|---|---|
| Flutter, Dart | 3.50.0, 3.14.0 | 3.50.3, 3.14.3 |
| zxing-cpp | 3.1.1 | 3.2.2 (fixes two reported vulnerabilities) |
| Emscripten | 6.0.13 | 7.0.5 |
| Android Gradle plugin | 9.3.1 | 9.3.3: 9.4 needs a Gradle that Flutter 3.50 does not support |
| Gradle, Kotlin | 9.5.0, 2.4.20 | same: the newest Flutter 3.50 supports |
| native_toolchain_c | 0.19.6 | 0.19.7 |
| test, very_good_analysis, material_ui | 1.33.0, 11.0.0, 1.11.1 | 1.34.0, 11.1.0, 1.14.0 |
| iOS, macOS, Android floors | 15.0, 12.0, API 24 | same: Flutter's own floors |

Two things were considered and left out. A pub workspace would force one
version of `test` on every package, and `flutter_test` pins an older
`test_api`, so quail would have to go back to an older `test`. Raising the
Dart floor above 3.13 would shut out apps for no gain.

## Phases

1. **Pipeline and versions.** `tool/verify.sh` runs every check the deleted
   CI ran; `tool/versions.env` pins the tools; dependencies and zxing-cpp
   are updated and the three workarounds removed.
2. **Generator speed.** Encoder, geometry, rasterizer, exporters and
   analyzer. Target: half the time or less on every case above.
3. **Reader latency.** The second chance and the frame quality. Target: a
   frame without a code in a quarter of the time.
4. **Dart, Flutter and structure.** Copies at the FFI boundary, scene
   building, the spike, long files, one grid index, an architecture guide
   and a README that explains the library instead of its history.
5. **Benchmark and release.** The new version against 0.0.15-dev.0 and
   against other QR libraries, on this Mac, an iOS simulator and an Android
   emulator; the example shows it; version 0.1.0-dev.0.

The outcome of every phase is recorded in
`benchmarks/improvement-2026-12.md`.

## Outcome

All five phases are done. Three targets were missed. Geometry did not reach
half the time: line patterns take 1.4 to 3.1 times less, other shapes 1.0 to
1.8, 20 to 60 microseconds at everyday sizes either way. SVG of plain squares
is 1.5 times faster instead of 2. The frame without a code takes 27 percent
of its old time instead of 25. Encoding, rasterizing, analysis and curved SVG
met theirs.

Not covered: Windows, Linux and GCC builds (this machine has none of them)
and physical phones.
