# Encoder benchmarks (M1)

Recorded 2026-11-19. Machine: Apple M3 Max, macOS (Darwin 25.6.0).

## C++ core

Build: `quail/native_test` with Homebrew clang 23.1.4, `-DCMAKE_BUILD_TYPE=Release`
(`-O3`), no sanitizers. Tool: `encode_bench` (std::chrono, one thread,
random binary payloads, seed 42).

| Case | Version | Runs | p50 | p95 |
|---|---|---|---|---|
| 1-M short payload, automatic mask | 1 | 5000 | 26.2 us | 32.8 us |
| 10-H full, automatic mask | 10 | 5000 | 216.0 us | 272.0 us |
| 10-H full, forced mask | 10 | 5000 | 24.5 us | 26.6 us |
| 40-L full, automatic mask | 40 | 500 | 4038.1 us | 4783.9 us |
| 40-L full, forced mask | 40 | 500 | 351.0 us | 448.5 us |

Against the section 8 targets:

- 10-H on desktop: target sub-millisecond; measured 0.22 ms p50, 0.27 ms p95.
  Met.
- Version 40 worst case on desktop: target well under a frame; measured
  4.0 ms p50, 4.8 ms p95, under half of a 120 Hz frame (8.3 ms). Met, with
  the caveat that 90% of the time is the eight-mask penalty search.
- 10-H on a mid-range Android phone: not measured. No device was available;
  this stays open until M11.

## Dart reference encoder (web fallback and oracle)

Tool: `quail/tool/bench_reference.dart`, same payload sizes.

| Case | Dart VM (JIT) p50 / p95 | AOT executable p50 / p95 |
|---|---|---|
| 1-M short payload | 81 / 118 us | 105 / 162 us |
| 10-H full | 716 / 817 us | 965 / 1008 us |
| 40-L full | 10.5 / 11.1 ms | 12.0 / 12.2 ms |

Numbers for dart2js and dart2wasm in a browser are measured in M10.

## Binary size after M1

Release APK of `quail_gallery`, `libquail.so` with the encoder and the
QR-only reader, checked by `tool/check_android_so.sh` (16 KB aligned, only
`qr_*` exported):

| ABI | M0 (reader spike) | M1 (encoder added) |
|---|---|---|
| arm64-v8a | 635,264 bytes | 676,016 bytes |
| armeabi-v7a | 519,796 bytes | 556,484 bytes |
| x86_64 | 663,664 bytes | 708,000 bytes |
