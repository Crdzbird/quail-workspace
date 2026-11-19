# Flutter widgets and logo solver (M4)

Recorded 2026-11-19 on an Apple M3 Max.

## Logo budget margin study (ADR 0015)

`quail/native_test/tools/logo_margin_study.cpp`: versions 1, 4, ..., 40 at
all four levels, rounded-rectangle logos at the largest size the budget
allows, 3 random payloads each, random pixels as logo artwork, 5 pixels per
module, decoded by zxing-cpp v3.1.1.

| Budget (share of floor(e/2) per block) | Clean | Blur 1 + noise 25 | Blur 2 + noise 40 |
|---|---|---|---|
| 1/4 | 165/165 | 165/165 | 143/165 (86.7%) |
| 1/2 (default) | 168/168 | 168/168 | 148/168 (88.1%) |
| 3/4 | 168/168 | 168/168 | 135/168 (80.4%) |
| 1/1 | 168/168 | 168/168 | 121/168 (72.0%) |

Every budget survives clean and moderate degradation. Under heavy blur
(a 5x5 box at 5 pixels per module) half the capacity performs like a
quarter and clearly better than three quarters or all of it, which supports
the default of one half. The `LogoSolver` test also decodes a maximum-size
logo at every version and level (160 of 160) under blur 1 and noise 25.

## Scene build and path creation

`quail_flutter/benchmark/scene_benchmark_test.dart` in the Flutter test VM
(JIT). `buildScene` covers encoding, the logo solver, geometry and one
`ui.Path` per layer.

| Case | buildScene p50 / p95 | ui.Path creation only p50 / p95 |
|---|---|---|
| 200 characters (about version 10), squares | 514 / 952 us | 48 / 58 us |
| 200 characters, circles | 568 / 789 us | 199 / 285 us |
| 200 characters, liquid | 403 / 479 us | 91 / 133 us |
| 3000 characters (about version 38), squares | 6489 / 7170 us | 505 / 588 us |
| 3000 characters, circles | 8945 / 12494 us | 2744 / 2926 us |
| 3000 characters, liquid | 7564 / 8192 us | 1067 / 1208 us |

The cache check that decides whether to rebuild costs 3 to 10 us, and the
widget test shows 30 rebuilds with equal inputs build the scene once.

Against section 8 (path build and `ui.Path` creation under one frame on a
mid-range phone): small and medium codes are far below it on desktop. Large
codes take most of a 120 Hz frame on desktop, mainly in encoding, and would
exceed it on a phone; `QuailCode` builds synchronously today. Moving large
scene builds to an isolate is planned with the R9 work in M5. Phone numbers
are not measured yet.
