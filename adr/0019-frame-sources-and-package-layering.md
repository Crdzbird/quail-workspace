# ADR 0019: Frame sources and scanner package layering

Status: Accepted (2026-11-20)

## Context

R14 asks for a `FrameSource` interface with optional capabilities (torch,
zoom, focus, lens) and a `CameraFrameSource` in `quail_camera` on the
official `camera` plugin. The session prompt sketches the layering as
`quail` then `quail_camera` then `quail_flutter` (`QuailScanner`). ADR 0009
fixed the camera plugin family and the platform matrix (Android, iOS; web
in M10; no desktop camera in v1).

Facts read on 2026-11-20 from the pub cache (versions unchanged since ADR
0009; `camera` 0.12.2, `camera_android_camerax` 0.7.6+1,
`camera_avfoundation` 0.11.1 are still the latest on pub.dev):

- `camera_android_camerax`'s `AndroidManifest.xml` declares
  `android.permission.CAMERA`, `android.permission.RECORD_AUDIO`,
  `android.permission.WRITE_EXTERNAL_STORAGE` (max SDK 28) and
  `<uses-feature android:name="android.hardware.camera.any" />` without
  `required="false"`. Manifest merging adds all of them to every app that
  depends on the plugin, and Google Play filters devices on a required
  feature.
- Minimums: Android `minSdk = 23`; iOS 13.0 (podspec and Package.swift).
- `CameraController` takes `ResolutionPreset` (low about 240p, medium
  about 480p, high about 720p, veryHigh about 1080p, ultraHigh about
  2160p, max), `fps` and `enableAudio`; it exposes `startImageStream`,
  `stopImageStream`, `pausePreview`, `resumePreview`, `setDescription`,
  `setFlashMode` (`FlashMode.torch`), `setZoomLevel` with min and max,
  `setFocusPoint` and `setFocusMode`.
- `CameraImage` gives `Plane`s with `bytes`, `bytesPerRow` and an optional
  `bytesPerPixel`; `CameraDescription` gives `lensDirection`,
  `sensorOrientation` and `lensType` (populated on iOS only, ADR 0009).
- Permission failures arrive as `CameraException` codes
  `CameraAccessDenied` (both platforms), `CameraAccessDeniedWithoutPrompt`
  and `CameraAccessRestricted` (iOS) and `CameraPermissionsRequestOngoing`
  (Android).

## Decision

- Layering differs from the prompt's sketch: `quail` (pure Dart, no
  Flutter) then `quail_flutter` (generator widgets and `QuailScanner`, no
  camera dependency) then `quail_camera` (`CameraFrameSource`, depends on
  `camera` and `quail_flutter`). An app that only draws codes adds no
  camera permission, feature or plugin; an app that scans adds
  `quail_camera`. Any other source (a file, a test fake, a future desktop
  or ML pipeline) plugs into the same scanner.
- In `quail` (pure Dart): `FrameSource` (`start`, `stop`, a broadcast
  `Stream<FrameView> frames`, `dispose`) and capability interfaces a
  source may also implement: `TorchControl`, `ZoomControl` (min, max,
  set), `FocusControl` (point in normalized frame coordinates) and
  `LensControl` (list lenses with direction and type, select one).
  Capabilities are discovered with `is` checks, so a source without a
  torch simply does not offer one.
- In `quail_flutter`: `PreviewSource`, a `FrameSource` that can also build
  its preview widget and report the preview geometry `QrViewport` needs
  (frame size, rotation, mirroring). The scanner maps decoded corners and
  the scan window through `QrViewport` (ADR 0018).
- In `quail_camera`: `CameraFrameSource` implements `PreviewSource` and all
  four capabilities on `CameraController`.
  - Stream format `ImageFormatGroup.yuv420` on both platforms; plane 0 is
    passed as gray8 with `bytesPerRow` as the row stride and no per-pixel
    Dart code. iOS `bgra8888` stays a fallback (ADR 0009).
  - Default `ResolutionPreset.high` (about 720p): enough module pixels at
    scanning distance and a frame size the decode times in
    `benchmarks/reader-m7.md` were measured near. Configurable.
  - `enableAudio: false` always.
  - Frame rotation comes from `sensorOrientation` and the device
    orientation; the front camera is marked as mirrored for the overlay
    mapping (decoding does not need it: the reader reads mirrored codes).
  - Lens: prefer a back `wide` lens where `lensType` is populated (iOS),
    the default back camera elsewhere; the `tryOtherLens` hint (ADR 0018)
    lets an app switch through `LensControl`.
  - iOS cannot pause the image stream (ADR 0009): pause stops the stream
    and resume starts it again.
- Errors are a sealed `ScannerFailure` in `quail_flutter`:
  `permissionDenied` (`CameraAccessDenied`,
  `CameraAccessDeniedWithoutPrompt`), `restricted`
  (`CameraAccessRestricted`), `noCamera` (no camera listed), and
  `sourceFailed` with the original error. `CameraPermissionsRequestOngoing`
  is retried once, not reported.
- Frame transport and back-pressure are unchanged: the plugin's copy, then
  one copy into native memory per decoded frame, latest frame wins
  (ADR 0008). Frames that arrive while a decode runs are dropped before
  any copy.
- Documentation for `quail_camera` states the merged Android entries and
  how an app removes the two it does not need (`RECORD_AUDIO` and
  `WRITE_EXTERNAL_STORAGE` with `tools:node="remove"`) or makes the
  camera feature optional (`android:required="false"`), and the iOS
  `NSCameraUsageDescription` key. No microphone key is needed.

## Consequences

- `quail_flutter` carries the scanner UI but never a camera permission.
- `quail_camera` depends on `quail_flutter`; that is the reverse of the
  prompt's sketch and is the point of this ADR.
- A camera on desktop or a platform ML pipeline can be added later as
  another `PreviewSource` package without touching the scanner.
- Minimums for scanning are Android API 23 and iOS 13.0, set by the plugin
  rather than by quail.

## Verify during M8

- What `bytesPerRow` and plane sizes the Pixel 7 Pro delivers at each
  preset, and whether Android delivers frames already rotated. Measured
  2026-11-20 at `high`: 1280 x 720, `bytesPerRow` 1280, not rotated (the
  back camera needs 90 degrees); see `quail_flutter/doc/device-matrix.md`.
- Frame rate actually delivered with `fps` unset and set. Measured with
  `fps` unset: 14 frames per second indoors; with `fps: 30`: 28.7 per
  second, every frame decoded.
