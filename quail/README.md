![quail: QR codes for Dart and Flutter](doc/banner.png)

# quail

Draws and reads QR codes from Dart, with or without Flutter, on one C++20
core. The same text and style give the same bytes on every platform. The
bird above is a working code: quail drew it, and it opens this page.

For widgets and the camera scanner, use
[quail_flutter](https://pub.dev/packages/quail_flutter).

## Install

```yaml
dependencies:
  quail: ^1.0.0
```

The core is compiled from source when your app is built, so the machine
that builds needs the C++ compiler Flutter already asks for on that
platform (Xcode, the Android NDK, Visual Studio or clang). There is nothing
else to install.

## Draw

```dart
import 'package:quail/quail.dart';

void main() {
  const style = QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
    finderFrame: EyeStyle(shape: EyeShape.squircle),
    finderBall: EyeStyle(shape: EyeShape.squircle),
  );
  final code = const QrEncoder().encode('https://example.com');
  final geometry = const QrRenderer(style: style).geometry(code);
  final report = const QrAnalyzer().analyze(code, geometry: geometry);

  print(report.verdict.name);
  print(geometry.toSvg());
}
```

`toSvg`, `toPdf` and `rasterize` export the code; `QrAnalyzer` says whether
the styled code should still scan. Styles cover dots, liquid, bar and chain
modules, line patterns, shaped eyes, outlines from circles to any figure,
palettes and logos placed from the error correction budget. With
`QrLogo.artwork` the code wraps the visible part of a logo instead of
leaving a box around it.

## Fix and size

```dart
final fix = QrStyleFixer(code: code).fix(style);
print(fix.changes);

const check = QrPrintCheck();
final mm = check.minimumWidth(geometry.widthModules, distance: 300);
```

`QrStyleFixer` moves a risky style into the safe envelope with the
smallest changes it can find and lists them. `QrPrintCheck` says how
large to print a code so a phone reads it from a given distance.

## Read

```dart
final scan = decodeFrame(
  FrameView(pixels: gray, width: width, height: height),
  pipeline: QrReadPipeline.styled,
);
for (final result in scan.results) {
  print(result.text);
}
```

`QuailReader` does the same on a worker isolate, for camera streams.
`QrReadPipeline.styled` also finds styled codes that plain readers miss.

## Leave the reader out

An app that only draws codes gets a library of about 200 KB with this in its
`pubspec.yaml`:

```yaml
hooks:
  user_defines:
    quail:
      reader: false
```

## Read other barcodes

quail reads QR codes by default. Data Matrix, Aztec, PDF417, MaxiCode and
linear barcodes are compiled in only when asked, to keep apps small:

```yaml
hooks:
  user_defines:
    quail:
      formats: [datamatrix, aztec, pdf417]
```

Then read them with a pipeline that asks for them:

```dart
final pipeline = QrReadPipeline.styled.withFormats(compiledFormats());
```

## Platforms

| Platform | State |
|---|---|
| Android, iOS, macOS | Built and tested, with device tests on an Android 16 emulator, an iPhone 18 Pro simulator (iOS 27.2) and macOS |
| Web | Tested in Chrome, as JavaScript and WebAssembly. Needs [quail_web](https://pub.dev/packages/quail_web) in Flutter apps |
| Linux | Built and tested on arm64 Ubuntu 24.04 with clang 18: native, Dart and Flutter tests and a release app |
| Windows | Built and tested on x64 with Visual Studio 2026 (MSVC 14.52): native, Dart and Flutter tests, a release app and its device tests |

## Learn more

- [Features](https://github.com/Crdzbird/quail-workspace/blob/main/docs/roadmap-1.0.md): the 58 features added for 1.0, from picture codes to paper backups.
- [Recipes](https://github.com/Crdzbird/quail-workspace/blob/main/docs/recipes.md): looks to copy.
- [Safe envelope](https://github.com/Crdzbird/quail-workspace/blob/main/docs/safe-envelope.md): which styles always scan.
- [Architecture](https://github.com/Crdzbird/quail-workspace/blob/main/docs/architecture.md): how the pieces fit.
- [Speed](https://github.com/Crdzbird/quail-workspace/blob/main/benchmarks/libraries-2026-12.md): quail next to other
  libraries.

## License

Apache-2.0. The reader uses a patched copy of
[zxing-cpp](https://github.com/zxing-cpp/zxing-cpp), also Apache-2.0, in
`third_party/zxing-cpp`.
