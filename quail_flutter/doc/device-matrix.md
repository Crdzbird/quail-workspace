# Scanner device matrix (R21, ADR 0009, 0020)

Devices the camera scanner has actually run on, with what was checked.
Rows are added only from real runs.

| Device | OS | Build | Camera | Result |
|---|---|---|---|---|
| Pixel 7 Pro | Android 17 | profile, `quail_gallery` `integration_test/camera_scan_test.dart` | back, `ResolutionPreset.high`, fps unset | 2026-11-20: frames 1280 x 720, row stride 1280, gray8 from the YUV plane, rotation 90; 141 frames in 10 s (14 per second), all decoded, none dropped; decode 0.47 ms p50, 1.2 ms p95; UI build 1.4 ms p95, raster 3.2 ms p95, 1 of 395 UI frames over 16 ms. No code in view. |
| Pixel 7 Pro | Android 17 | profile, same test, `--dart-define=CAMERA_FPS=30` | back, `high`, `fps: 30` | 2026-11-20: 431 frames in 15 s (28.7 per second), all decoded, none dropped; decode 0.67 ms p50, 4.7 ms p95; UI build 0.9 ms p95, raster 7.3 ms p95, 2 of 471 UI frames over 16 ms. Screenshot: upright preview, dimmed outside, brackets, scan line, torch, lens and zoom controls drawn. No code in view. |

| Pixel 7 Pro | Android 17 | profile, same test, 30 fps, 15 s | back, `high`, `fps: 30`, aimed at code P01 shown on a laptop screen | 2026-11-20: first `CodeAppeared` 2,607 ms after the scanner was pumped (includes spawning the reader and opening the camera); a code in 372 of 394 decoded frames; 26.3 frames per second; decode 0.70 ms p50, 3.7 ms p95; 3 of 468 UI frames over 16 ms. Screenshot: the `CodeOutline` polygon sits on the code's edges in the live preview. The payload text was not recorded by the test. |

Not run yet:

- iOS: no device was connected; the simulator has no camera.
- Web camera scanning is part of M10.
