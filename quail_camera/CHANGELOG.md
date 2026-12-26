# Changelog

## 1.0.0

- First stable version.
- Breaking: only `CameraFrameSource` is exported; the frame and lens helper
  functions are gone from the public API.

## 0.1.0-dev.2

- Depends on quail and quail_flutter 0.1.0-dev.2. No change of its own.

## 0.1.0-dev.1

- First version for pub.dev: an example and topics. Depends on `quail` and
  `quail_flutter` by version. Nothing changes in the API.
- The version jumps from 0.0.2 to match `quail`.

## 0.0.2-dev.0

- M8 (ADR 0019): `CameraFrameSource` on `camera` 0.12.x for Android and
  iOS: the YUV 420 luma plane as gray8 frames with the preview geometry,
  torch, zoom, focus, lens selection and freeze; permission errors mapped
  to scanner failures; `frameOf`, `frameRotation`, `lensOf`,
  `preferredCamera` and `failureOf`.
- Depends on `quail_flutter` for `PreviewSource`.

## 0.0.1-dev.0

- Package skeleton (M0).
