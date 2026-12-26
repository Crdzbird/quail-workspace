# quail_camera

Camera frames for the quail scanner, on the official Flutter `camera`
plugin (Android and iOS). `CameraFrameSource` is a `PreviewSource` for
`QuailScanner` and `ScannerController` from
[quail_flutter](https://pub.dev/packages/quail_flutter)
([ADR 0019](https://github.com/Crdzbird/quail-workspace/blob/main/adr/0019-frame-sources-and-package-layering.md)).

```yaml
dependencies:
  quail_camera: ^0.1.0-dev.2
  quail_flutter: ^0.1.0-dev.2
```

```dart
final controller = ScannerController(source: CameraFrameSource());

QuailScanner(
  controller: controller,
  onDetect: (code) => debugPrint(code.result.text),
);
```

- Frames: the plugin's YUV 420 stream; plane 0 (luma) goes to the reader
  as gray8 with its row stride, with no per-pixel Dart code. The plugin
  copies each frame once; quail copies the frames it decodes once more,
  into native memory.
- Defaults: about 720p (`ResolutionPreset.high`), the platform's frame
  rate, no audio, the back wide lens where the platform reports lens
  types.
- Controls: torch, zoom, tap to focus (best effort), lens switch and
  freeze, all offered to the scanner through `quail` capability
  interfaces.
- Minimums: Android API 23 and iOS 13.0, set by the camera plugin.

## Platform setup

Android: the camera plugin's manifest adds `CAMERA`, `RECORD_AUDIO`,
`WRITE_EXTERNAL_STORAGE` (up to API 28) and a required
`android.hardware.camera.any` feature to every app that depends on it. A
scanner needs only `CAMERA`. To drop the rest and stay installable on
devices without a camera, add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:tools="http://schemas.android.com/tools">
    <uses-feature android:name="android.hardware.camera.any" android:required="false" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" tools:node="remove" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" tools:node="remove" />
```

The plugin asks for the camera permission when the scanner starts. A
refusal shows `QuailScanner`'s permission view (`CameraPermissionDenied`).

iOS: add `NSCameraUsageDescription` to `ios/Runner/Info.plist`. No
microphone key is needed.

Apps that only draw codes depend on `quail_flutter` alone and get none of
these entries.
