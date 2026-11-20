# Camera scanner (M8)

Recorded 2026-11-20 on a Pixel 7 Pro (Android 17), profile build of
`quail_gallery/integration_test/camera_scan_test.dart` run with
`flutter drive --profile --no-dds`: `QuailScanner` with default layers over
`CameraFrameSource` (back camera, `ResolutionPreset.high`), every frame
through the `balanced` pipeline on the reader isolate.

| Run | Frames per second | Decoded | Dropped | Decode p50 / p95 | UI frames over 16 ms | Code |
|---|---|---|---|---|---|---|
| fps unset, 10 s | 14.1 | 141 of 141 | 0 | 0.47 / 1.20 ms | 1 of 395 | none in view |
| `fps: 30`, 15 s | 28.7 | 431 of 431 | 0 | 0.67 / 4.75 ms | 2 of 471 | none in view |
| `fps: 30`, 15 s | 26.3 | 394 of 395 | 0 | 0.70 / 3.70 ms | 3 of 468 | P01 on a laptop screen: in 372 frames, first read 2,607 ms after the scanner appeared |

- Frames arrive as 1280 x 720 gray8 (the Y plane) with a row stride of
  1280 and need a 90 degree rotation; the reader reads them unrotated.
- The 2,607 ms to the first read include spawning the reader isolate and
  opening the camera; the test does not separate them.
- UI build stayed under 1 ms and raster under 7.3 ms at p95 while
  scanning.
- A screenshot during the code run shows the code outline on the code in
  the live preview (overlay mapping through `QrViewport`, ADR 0018).

Not measured: iOS (no device connected), long-run memory (M11 soak),
battery.
