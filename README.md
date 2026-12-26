![quail: QR codes for Dart and Flutter](brand/banner.png)

# quail

Dart and Flutter packages that draw and read QR codes on one deterministic
C++20 core. C++ computes, Flutter paints: the same payload and style give the
same bytes on every platform quail builds for.

The bird above is a working code: quail drew it, and it opens the package
page. Version 1.0 keeps its public API stable until 2.0 (ADR 0032).

```yaml
dependencies:
  quail_flutter: ^1.0.0
  quail_camera: ^1.0.0 # to scan with the camera
  quail_web: ^1.0.0 # for web apps
```

## What it does

- **Draws** codes in any version and level, with dots, liquid, bar and chain
  modules, line patterns such as spirals and rosettes, shaped eyes, outlines
  from circles to hearts, gradients, palettes, logos and animation.
- **Checks** that a styled code still scans: an analyzer scores it, a safe
  envelope says which styles always read, and logos are placed from the error
  correction budget of each block.
- **Reads** codes from camera frames and images, off the UI thread, including
  styled codes other readers miss, and tells what they contain (links, Wi-Fi,
  contacts, payments) and what looks dangerous.
- **Exports** SVG, PDF and pixels.
- **Goes further** than a QR library usually does: codes that carry a
  photo, a hidden watermark or three layers of colour; nested, overlay,
  tactile and pre-warped codes for bottles and floors; signed, sealed,
  rotating and shared-secret codes and copy detection; files sent as a
  stream of codes, backed up on paper or played as sound; and a scan
  doctor, print grading and an X-ray of any code. The
  [roadmap](docs/roadmap-1.0.md) lists all 58 features added for 1.0.

It is also fast: a link becomes modules in 11 microseconds on an M3 Max, 2.4
times faster than libqrencode and 7 times faster than the Dart package `qr`
([benchmarks/libraries-2026-12.md](benchmarks/libraries-2026-12.md)).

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

More looks to copy: [docs/recipes.md](docs/recipes.md).

![Five looks from the recipes: chains, bars with a logo, gold dots, a round badge and a spiral](brand/looks.png)

## Scan with the camera

```dart
import 'package:flutter/widgets.dart';
import 'package:quail_camera/quail_camera.dart';
import 'package:quail_flutter/quail_flutter.dart';

final controller = ScannerController(source: CameraFrameSource());

Widget scanner() => QuailScanner(
  controller: controller,
  onDetect: (code) => debugPrint(code.result.text),
);
```

Pass `pipeline: QrReadPipeline.styled` to the controller to look harder for
styled codes.

## Without Flutter

```dart
import 'package:quail/quail.dart';

void main() {
  final code = const QrEncoder().encode('https://example.com');
  final geometry = const QrRenderer().geometry(code);
  final report = const QrAnalyzer().analyze(code, geometry: geometry);
  print('${report.verdict.name}, ${geometry.toSvg().length} bytes of SVG');
}
```

## Packages

| Folder | What it is |
|---|---|
| `quail` | The C++ core, its build hook and the headless Dart API |
| `quail_flutter` | `QuailCode`, brushes, animation and the scanner widget |
| `quail_camera` | Camera frames for the scanner, on the official `camera` plugin |
| `quail_web` | The core as WebAssembly and the reader's Worker |
| `quail_trust` | Signed, rotating, sealed and shared-secret codes, a phone handshake and copy detection |
| `quail_gallery` | The example app: every feature, and a page that times the core on your device |
| `quail_extension` | A Chrome and Firefox extension that draws a random code for the current page |
| `quail_element` | A `<quail-code>` web component and JavaScript API on the WebAssembly core; not published |
| `quail_cli` | Command line label sheets from a CSV, as PDF or SVG; not published |

They depend on each other by version, as published; in this repository each
`pubspec_overrides.yaml` points them at the sibling folders. The core is
compiled from source when the app is built; there is nothing to download and
no CMake or CocoaPods step.

On the web, call `await QuailWeb.ensureInitialized()` (from `quail_web`) in
`main` before drawing. Without Flutter, call `await Quail.initialize()`.

An app that only draws codes can leave the reader out and gets a library of
about 200 KB:

```yaml
hooks:
  user_defines:
    quail:
      reader: false
```

## Learn more

- [docs/architecture.md](docs/architecture.md): how the pieces fit, where to
  change what.
- [docs/roadmap-1.0.md](docs/roadmap-1.0.md): the 58 features added for
  1.0, each with its design record.
- [docs/recipes.md](docs/recipes.md): looks to copy.
- [docs/safe-envelope.md](docs/safe-envelope.md): which styles always scan.
- [docs/c-abi.md](docs/c-abi.md): the C interface.
- [adr/](adr/README.md): why things are as they are.
- [docs/milestones.md](docs/milestones.md) and [benchmarks/](benchmarks):
  what was measured, when and how.

## Verifying a change

There is no hosted CI. `tool/verify.sh` is the pipeline: a change is green
when it passes on the machine that made it. Without arguments it runs the
static checks, the native, Dart and Flutter tests and the web build; `all`
adds the sanitizers, fuzzers and the Android and Apple builds. The pinned
tool versions are in [tool/versions.env](tool/versions.env).

```bash
tool/verify.sh
```

The web build needs Emscripten 7. `quail_web/assets/quail.js` and
`quail.wasm` are build outputs and are not committed; this builds them alone:

```bash
tool/build_wasm.sh
```

Every platform is tested: Android, iOS and macOS here, Linux in Docker
(arm64 Ubuntu 24.04, clang 18) and Windows on a one-off GitHub runner (x64,
Visual Studio 2026). The device tests run on each.

The logo, icons and banner are in [brand/](brand) and are built by
`brand/build.py`. How to release a version:
[docs/publishing.md](docs/publishing.md).

## License

Apache-2.0. Third-party components and pinned versions are listed in
[THIRD_PARTY.md](THIRD_PARTY.md).
