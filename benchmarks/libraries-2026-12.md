# quail against other libraries

Measured on 2026-12-19 on an M3 Max with Apple clang at `-O3` and Dart
3.14.3 release builds. Other work was running on the machine: read the
ratios, not the last digit. To repeat it:

```bash
cmake -S benchmarks/native_libs -B build/libs -G Ninja && ninja -C build/libs compare_encoders compare_readers corpus_dump
```

```bash
build/libs/compare_encoders
```

`compare_readers` takes the folder `corpus_dump --all` wrote. The Dart
comparisons are in `dart_generators` and `dart_readers`.

## Drawing: text to modules

All at level M without raising it, with automatic version, segments and
mask. The version each library chose is in brackets; they agree.

| Text | quail | Nayuki 1.8.0 | libqrencode 4.1.1 |
|---|---|---|---|
| Link, 33 characters | 11.4 us (3) | 85.9 us (3) | 27.0 us (3) |
| Digits and capitals, 60 | 11.1 us (3) | 83.7 us (3) | 28.0 us (3) |
| Letters, 200 | 29.5 us (10) | 405.3 us (10) | 102.5 us (10) |
| Letters, 1,000 | 122.9 us (26) | 2338.4 us (26) | 743.8 us (26) |
| Letters, 2,300 | 286.1 us (40) | 5513.6 us (40) | 1728.5 us (40) |

Every library here scores all eight masks, which is most of the work. quail
scores 64 modules at a time.

From Dart, against the encoder under `qr_flutter` (`qr`) and the port of
ZXing (`zxing2`). quail's time includes the FFI call and both copies.

| Text | quail | qr 4.0.1 | zxing2 0.2.4 |
|---|---|---|---|
| Link, 33 characters | 13 us | 93 us | 173 us |
| Letters, 200 | 32 us | 551 us | 1040 us |
| Letters, 1,000 | 133 us | 2954 us | 5943 us |
| Letters, 2,300 | 298 us | 7400 us | 12674 us |

## Reading

The corpus is quail's own: 663 codes in the 51 styles quail can draw, each
under a simulated condition, and 30 images without a code. It is made of the
styled codes quail is built for, so it flatters quail; on plain square codes
the gap to zxing-cpp is small. A code counts when the text is right.

| Condition | Codes | quail | zxing-cpp 3.2.2 | quirc 92ebeb5 |
|---|---|---|---|---|
| blur1 | 51 | 51 | 41 | 17 |
| blur2 | 51 | 48 | 42 | 11 |
| clean | 51 | 51 | 48 | 21 |
| contrast | 51 | 51 | 48 | 25 |
| damage | 51 | 51 | 48 | 23 |
| glare | 51 | 51 | 48 | 21 |
| inverted | 51 | 51 | 48 | 0 |
| logo | 51 | 51 | 51 | 34 |
| mirrored | 51 | 51 | 48 | 33 |
| noise | 51 | 44 | 40 | 22 |
| perspective | 51 | 48 | 48 | 11 |
| rotate17 | 51 | 51 | 48 | 19 |
| small | 51 | 50 | 35 | 20 |
| all | 663 | 649 | 593 | 257 |

| Reader | Median | p95 | Median without a code | False reads |
|---|---|---|---|---|
| quail | 114 us | 601 us | 419 us | 0 |
| zxing-cpp 3.2.2 | 85 us | 420 us | 36 us | 0 |
| quirc 92ebeb5 | 630 us | 2061 us | 188 us | 0 |

quail is zxing-cpp plus its own second chance, which runs when zxing-cpp
finds nothing. That is why it is never faster than zxing-cpp and why it reads
56 more codes. No reader here claimed a code where there was none.

In Dart, over the same images, median over all 693:

| Reader | Read of 663 | Wrong | Crashes | Median |
|---|---|---|---|---|
| quail balanced | 593 | 0 | 0 | 224 us |
| quail styled | 649 | 0 | 0 | 249 us |
| quail stillImage | 655 | 0 | 0 | 411 us |
| zxing2 0.2.4 | 292 | 151 | 1 | 704 us |
| qr_code_vision 0.1.2 | 257 | 0 | 18 | 2229 us |

zxing2 finds 443 codes; in the 151 counted as wrong it replaces the accented
and Chinese letters of the text. `stillImage` is the pipeline for photos,
with three binarizers.

## Not compared

- `mobile_scanner` and ML Kit: platform plugins that only run inside an app,
  so they cannot read this corpus from a command line.
- `flutter_zxing`: wraps the zxing-cpp measured above.
- Styled drawing: no other library here computes liquid modules, patterns or
  a scannability score, so there is nothing to time against.
