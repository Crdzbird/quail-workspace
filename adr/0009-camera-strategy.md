# ADR 0009: Camera strategy and platform matrix

Status: Proposed (2026-11-19)

## Context

R14 puts camera access behind a `FrameSource` built on the official `camera`
plugin family. The owner wants camera scanning on Android, iOS and web in v1,
with desktop decided after checking what the plugins really do.

Facts read on 2026-11-19 from the sources of the exact versions in the pub
cache:

| Package | Publisher | Endorsed by `camera` 0.12.2 | Frame streaming | Stream formats | Focus point | Zoom | Lens type |
|---|---|---|---|---|---|---|---|
| `camera_android_camerax` 0.7.6+1 | flutter.dev | yes (Android) | yes | yuv420 (nv21 delivered as yuv420), jpeg | yes | yes | not populated |
| `camera_avfoundation` 0.11.1 | flutter.dev | yes (iOS) | yes, no pause or resume | bgra8888, yuv420 | yes | yes | populated |
| `camera_web` 0.3.6 | flutter.dev | yes (web) | yes | RGBA; `MediaStreamTrackProcessor` when present, else a `requestAnimationFrame` loop over canvas or `OffscreenCanvas` `getImageData` | yes | yes | n/a |
| `camera_windows` 0.3.1 | flutter.dev | no | no (`supportsImageStreaming` not overridden) | n/a | yes | yes | n/a |
| `camera_desktop` 2.0.0 | hugo.ml (third party) | no | yes, through a shared native buffer read over FFI | BGRA | no (throws) | no (1.0 only) | n/a |

`CameraLensType` in `camera_platform_interface` 2.15.1 has `wide`,
`telephoto`, `ultraWide` and `unknown`. Correction to the research notes:
`camera_windows` and `camera_desktop` are not endorsed by `camera` 0.12.2;
its pubspec names default packages for Android, iOS and web only.

Frame bytes arrive in Dart as `Uint8List` planes, so the plugin has already
copied them once. `dart:ffi` lets a leaf `@Native` call read a `Uint8List`
in place through `.address` (documented in the SDK's `dart:ffi`).

## Decision

- `quail` stays camera free. `quail_camera` implements `FrameSource` on
  `camera` 0.12.x for Android, iOS and web.
- Android requests `ImageFormatGroup.yuv420` and passes the Y plane as gray8
  with its row stride. iOS requests `yuv420` and does the same; `bgra8888` is
  accepted as a fallback. Web receives RGBA and converts to gray8 inside the
  WASM module.
- Frame transport: the plugin's copy is unavoidable. quail adds at most one
  more copy, a `memcpy` of the Y plane into the native single-slot mailbox on
  the isolate that received the frame, through a leaf call that reads the
  `Uint8List` by `.address`. Decoding happens on a native worker thread (ADR
  0008). The README states this honestly as "one copy after the plugin".
- Desktop camera is not in v1. `camera_windows` cannot stream, and
  `camera_desktop` is third party with no focus or zoom. Desktop v1 covers
  still images, files and raw buffers. An optional adapter package on
  `camera_desktop` can follow after v1 without changing `FrameSource`.
- Close-focus lens selection uses `CameraLensType` where populated (iOS) and
  falls back to the default back camera elsewhere.

## Consequences

- iOS cannot pause the stream; `quail_camera` stops and restarts it.
- Web frame rate depends on `MediaStreamTrackProcessor` support; the
  `requestAnimationFrame` path is throttled per R22.
- The device matrix in `quail_flutter/doc/device-matrix.md` records real
  results from M8 onward.
