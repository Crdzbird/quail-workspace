# Animation and render caching (M5)

Recorded 2026-11-19 with Flutter 3.50.0 on an Apple M3 Max (macOS 26.6.2)
and a Pixel 7 Pro (Android 17, 120 Hz panel).

## Frame times during animation (R8, R9)

`quail_gallery/integration_test/motion_perf_test.dart`, profile mode,
`flutter drive --profile` (Pixel 7 Pro with `--no-dds`, which the timeline
connection needs on Android). A 360 x 360 logical `QuailCode` runs four
forward and reverse cycles (9.6 s) of the named effect while the timeline
is traced. Times are in milliseconds, from `TimelineSummary`.

The renderer was chosen with `--enable-impeller` or `--no-enable-impeller`;
the logs do not print which backend actually ran, so the Skia rows rely on
the flag being honoured (raster times do differ between the two runs).

| Device, renderer | Case | Build p90 / p99 / worst | Raster p90 / p99 / worst | Missed build / raster (16 ms) | GC new / old |
|---|---|---|---|---|---|
| Pixel 7 Pro, Impeller | ripple, version 3, squares | 1.84 / 2.28 / 2.96 | 3.32 / 3.91 / 7.33 | 0 / 0 | 4 / 0 |
| Pixel 7 Pro, Impeller | wave, version 3, dots | 2.14 / 2.63 / 3.47 | 3.42 / 4.40 / 4.89 | 0 / 0 | 0 / 0 |
| Pixel 7 Pro, Impeller | ripple, version 3, liquid (mask mode) | 2.13 / 2.73 / 3.33 | 4.04 / 4.66 / 5.00 | 0 / 0 | 2 / 0 |
| Pixel 7 Pro, Impeller | ripple, 930 bytes, dots | 2.22 / 2.48 / 4.18 | 3.62 / 4.02 / 22.63 | 0 / 1 | 2 / 0 |
| Pixel 7 Pro, Skia | ripple, version 3, squares | 1.90 / 2.32 / 3.21 | 5.61 / 6.22 / 6.32 | 0 / 0 | 4 / 0 |
| Pixel 7 Pro, Skia | wave, version 3, dots | 2.09 / 2.66 / 3.37 | 5.12 / 5.84 / 6.01 | 0 / 0 | 2 / 0 |
| Pixel 7 Pro, Skia | ripple, version 3, liquid (mask mode) | 2.04 / 2.47 / 3.15 | 5.10 / 5.85 / 7.21 | 0 / 0 | 0 / 0 |
| Pixel 7 Pro, Skia | ripple, 930 bytes, dots | 2.12 / 2.71 / 3.94 | 5.05 / 5.96 / 6.36 | 0 / 0 | 0 / 0 |
| macOS, Impeller | ripple, version 3, squares | 0.26 / 0.47 / 0.49 | 0.89 / 1.81 / 1.98 | 0 / 0 | 8 / 0 |
| macOS, Impeller | wave, version 3, dots | 0.46 / 0.61 / 0.63 | 1.55 / 1.93 / 2.32 | 0 / 0 | 2 / 0 |
| macOS, Impeller | ripple, version 3, liquid (mask mode) | 0.54 / 0.67 / 0.71 | 1.67 / 2.11 / 2.34 | 0 / 0 | 2 / 0 |
| macOS, Impeller | ripple, 930 bytes, dots | 0.54 / 0.67 / 0.74 | 1.90 / 2.54 / 4.36 | 0 / 0 | 2 / 0 |
| macOS, Skia | ripple, version 3, squares | 0.46 / 0.61 / 1.06 | 2.05 / 2.35 / 7.66 | 0 / 0 | 6 / 0 |
| macOS, Skia | wave, version 3, dots | 0.48 / 0.63 / 1.92 | 2.32 / 2.71 / 7.85 | 0 / 0 | 2 / 0 |
| macOS, Skia | ripple, version 3, liquid (mask mode) | 0.35 / 0.41 / 0.58 | 1.83 / 2.09 / 2.58 | 0 / 0 | 2 / 0 |
| macOS, Skia | ripple, 930 bytes, dots | 0.42 / 0.61 / 0.70 | 2.02 / 2.46 / 20.09 | 0 / 1 | 4 / 0 |

Reading:

- Against section 8 (frame build plus raster within budget on Impeller):
  on the Pixel 7 Pro, p99 build plus p99 raster is at most 7.39 ms on
  Impeller (liquid case), inside the 8.3 ms budget of its 120 Hz panel. One raster frame
  per large-code run (22.6 ms Impeller, 20.1 ms macOS Skia) misses; it is a
  single worst frame, not repeated, and its cause (likely first use of a
  pipeline) is not yet investigated.
- Every run produced about 240 frames in 9.6 s (about 25 per second) on
  both devices, below the panel rates. The per-frame times above show the
  work fits in a frame; the low frame count comes from the test harness
  and was not investigated further, so these runs do not prove sustained
  120 frames per second.
- Old-generation GCs: none in any run. New-generation GCs: 0 to 8 per run
  (framework and test harness allocations included). quail itself creates
  no `Path`, `Picture`, `Shader` or `Image` per frame (code review and the
  paint counters in `test/motion/motion_widget_test.dart`); it does create
  small `Color` objects when it sets alphas.
- Web: styled codes and animation are not available on the web until the
  WASM backend (M10), so there are no web numbers.
- iOS: no physical iPhone was available; the simulator cannot run profile
  mode. See the device decode check below.

## CPU cost per frame and per transition

`quail_flutter/benchmark/motion_benchmark_test.dart`, Flutter test VM
(JIT), recording a frame into a `PictureRecorder` (no rasterization), 300
frames; transition setup (field states, field images, paints), 30 runs.

| Case | Paint recording per frame p50 / p95 | Transition setup p50 / p95 |
|---|---|---|
| version ~10, squares (shape mode) | 18 / 31 us | 177 / 588 us |
| version ~10, liquid (mask mode) | 14 / 41 us | 94 / 171 us |
| version ~38, squares | 11 / 30 us | 609 / 797 us |
| version ~38, liquid | 10 / 15 us | 565 / 713 us |

Per-frame cost does not grow with the code: only uniforms change.

## Device decode check (shader coordinates)

`quail_gallery/integration_test/motion_render_test.dart` captures frames
at progress 0 and 0.5 of a radial fade-and-scale reveal with floor 0.8
(squares, dots and liquid modules) and decodes them with the product
reader. It passes on the Pixel 7 Pro (Impeller and Skia flags), on macOS
(Impeller and Skia flags) and on the iPhone 17 simulator (iOS 27.2, debug
mode, default renderer), which confirms the shader's local coordinate
space on those backends.

The same check found a real bug: on Android `libquail.so` did not link
libm and failed to load (`atan2` from zxing-cpp). The hook now links `m`
on Android and Linux, and `tool/check_android_so.sh` checks that
`libm.so` is a needed library.

## Background scene builds

`buildScene` time in the Flutter test VM (JIT), default level M, 25 runs:

| UTF-8 bytes | Version | p50 | p95 |
|---|---|---|---|
| 100 | 6 | 372 us | 722 us |
| 300 | 13 | 1057 us | 1204 us |
| 500 | 17 | 1580 us | 1756 us |
| 900 | 24 | 2772 us | 3066 us |
| 1200 | 29 | 3890 us | 4225 us |
| 2000 | 38 | 5811 us | 6569 us |

About 3 us per byte on this desktop. `QuailCode` builds payloads of 256
bytes or more in a background isolate (`backgroundBuildBytes`): on a phone
several times slower than this desktop, 256 bytes is about one 120 Hz
frame. Phone build timings are not yet recorded per size.
