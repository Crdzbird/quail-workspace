![Five QR codes drawn by quail: chains, bars with a logo, gold dots, a round badge and a spiral](doc/looks.png)

# quail_flutter

QR codes that look like your app and still scan: widgets to draw, animate
and scan them, on the C++ core of [quail](https://pub.dev/packages/quail).

## Install

```yaml
dependencies:
  quail_flutter: ^0.1.0-dev.2
```

It exports everything in `quail`, so one import is enough. The core is
compiled when your app is built; there is no CMake or CocoaPods step. This
is a preview: the API may still change.

## Draw a code

```dart
import 'package:flutter/widgets.dart';
import 'package:quail_flutter/quail_flutter.dart';

const code = QuailCode(
  data: 'https://example.com',
  style: QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
    finderFrame: EyeStyle(shape: EyeShape.squircle),
    finderBall: EyeStyle(shape: EyeShape.squircle),
  ),
  brushes: QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF4A148C), Color(0xFFC2185B)],
    ),
  ),
);
```

The five looks above are in the
[recipes](https://github.com/Crdzbird/quail-workspace/blob/main/docs/recipes.md), ready to copy. Light codes on a dark
background need a scanner that reads inverted codes; in debug builds quail
prints a note when a style leaves the
[safe envelope](https://github.com/Crdzbird/quail-workspace/blob/main/docs/safe-envelope.md).

## Add a logo

```dart
QuailCode(
  data: 'https://example.com',
  logo: QuailLogo(
    image: const AssetImage('assets/mark.png'),
    spec: const QrLogo.share(0.25),
  ),
);
```

The logo is placed from the error correction budget, so the code still
scans. The modules wrap the visible part of the image, with an even ring of
light space, instead of leaving a box around it. `tint: true` paints a
one-colour logo in the code's colour or gradient.

## Draw a random look

```dart
final code = 'https://example.com'.toRandomQuailCode(seed: 7);
```

The same seed always gives the same look.

## Scan

`QuailScanner` shows a preview, finds codes off the UI thread and reports
them. Camera frames come from
[quail_camera](https://pub.dev/packages/quail_camera):

```dart
final controller = ScannerController(source: CameraFrameSource());

Widget scanner() => QuailScanner(
  controller: controller,
  onDetect: (code) => debugPrint(code.result.text),
);
```

## On the web

Add [quail_web](https://pub.dev/packages/quail_web) and call
`await QuailWeb.ensureInitialized()` in `main`.

## Example app

[quail_gallery](https://github.com/Crdzbird/quail-workspace/tree/main/quail_gallery) shows every
feature.

## License

Apache-2.0.
