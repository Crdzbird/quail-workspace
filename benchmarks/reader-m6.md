# Reader core (M6)

Recorded 2026-11-19 with Flutter 3.50.0 on an Apple M3 Max (macOS 26.6.2)
and a Pixel 7 Pro (Android 17).

## Reader latency (section 8)

A 1280 x 720 gray8 frame (light gray background) with one clear version 3
code at 6 pixels per module, off centre, and the same frame without a code.
Each time includes copying the frame into native memory once (ADR 0008).

| Device | Frame | `fast` p50 / p95 | `balanced` p50 / p95 | `thorough` p50 / p95 |
|---|---|---|---|---|
| Pixel 7 Pro, profile | one code | 795 / 891 us | 764 / 798 us | 807 / 839 us |
| Pixel 7 Pro, profile | no code | 716 / 749 us | 705 / 740 us | 872 / 910 us |
| M3 Max, Dart JIT | one code | 577 / 622 us | 622 / 647 us | 657 / 675 us |
| M3 Max, Dart JIT | no code | 430 / 466 us | 458 / 473 us | 632 / 650 us |

Every run with a code decoded it. On the Pixel 7 Pro, a full round trip
through `QuailReader` (copy, send to the worker isolate, decode, reply) of
the frame with a code took 890 us p50 and 1469 us p95 over 50 frames.

Sources: `quail/tool/bench_reader.dart` (desktop, 100 runs each) and
`quail_gallery/integration_test/reader_bench_test.dart` with
`test_driver/data_driver.dart` (`flutter drive --profile --no-dds`, 100
runs each after 10 warm-up runs).

Against the target (a few milliseconds up to low tens of milliseconds on a
mid-range phone): a clean frame takes under 1 ms on the Pixel 7 Pro, which
is a high-end phone, not a mid-range one. Real camera frames (blur, glare,
small codes) cost more and are measured with the corpus in M7; time to
first decode and CPU use during continuous scanning need the camera (M8).

## Binary size (ADR 0011)

`libquail.so` in a release APK, bytes:

| Build | arm64-v8a | armeabi-v7a | x86_64 |
|---|---|---|---|
| Default (generator and QR reader), M6 | 784,360 | 672,176 | 830,960 |
| Budget | 917,504 | 786,432 | 983,040 |
| Generator only (`reader: false`), M6 | 179,480 | 160,480 | 190,616 |
| Budget | 229,376 | 212,992 | 245,760 |

The M6 reader layer (frame validation, options, result serialisation)
adds 25,520 bytes on arm64 over M5; `tool/check_android_so.sh` enforces
both budgets in CI.

## Fuzzing

`quail/native_test/fuzz/read_fuzzer.cpp` with ASan and UBSan: 3,633,352
runs in 91 s, no crash, starting from an empty corpus.
