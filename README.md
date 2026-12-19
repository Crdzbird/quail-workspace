# quail workspace

quail is a Dart and Flutter package family that generates and reads QR codes
on one deterministic C++20 core. C++ computes, Flutter paints.

Status: milestone M7 (reader intelligence). Nothing is
published and no public API is stable yet.

## Packages

| Folder | What it is | State |
|---|---|---|
| `quail` | Headless Dart API, FFI bindings, build hook, C++ core | Generator (M1 to M4) and reader core (M6): `QuailReader`, pipelines, multi-code tracking, typed content and `ContentGuard` |
| `quail_web` | Web assets: the core as WASM and the reader's Worker | M10: `QuailWeb.ensureInitialized` loads the core in a Flutter web app |
| `quail_flutter` | Widgets, painters, animation, scanner UI | M5: `QuailCode` with brushes, backgrounds, logos, contrast guard, animation (`QuailMotion`) and background scene builds |
| `quail_camera` | `FrameSource` on the official `camera` plugin | skeleton |
| `quail_cli` | Batch render and export | skeleton |
| `quail_gallery` | Example and spike app | shows the M0 spike on each platform |
| `quail_extension` | Chrome and Firefox extension: a random, scannable QR code for the current page | ADR 0027 |

Packages are flat sibling folders linked with `path:` dependencies.

## What M0 has verified

- The build hook compiles the core and the QR-only zxing-cpp reader from
  source with `native_toolchain_c`, with no CMake at app build time.
- Release builds succeed for Android (arm64-v8a, armeabi-v7a, x86_64, all
  16 KB aligned), iOS device and simulator, and macOS. Every library exports
  only `qr_*` symbols.
- The spike decodes a code made by an independent encoder on the macOS host
  (`dart test`), in the iOS simulator and in a browser through WASM.
- Not yet verified: Windows and Linux builds (there is no CI; verification
  is local on macOS), Android at runtime (no emulator on the development
  machine), any physical device.

## What M1 has verified

- Conformance: ISO/IEC 18004 examples (sections 7.4.3 and 7.4.4, Annex I)
  and Table 7 capacities at versions 1, 10 and 40.
- Tables cross-checked against zxing-cpp's version tables for all 40
  versions and 4 levels.
- One million random payloads give matrices identical to the Nayuki
  reference encoder for the same segments, version and mask.
- zxing-cpp reads random payloads at every version, level and mask, and the
  maximum capacity of all 160 version and level pairs.
- OpenCV 5.1.0 (not part of quail) reads 988 of 989 random text symbols with
  no wrong payload; the one miss is an ECI symbol that zxing-cpp reads.
- The pure-Dart reference encoder matches the C++ core byte for byte, and
  both reproduce 181 committed golden hashes on macOS. Linux and Windows
  are not checked: there is no CI, verification is local.
- Ten minutes of libFuzzer with ASan and UBSan found nothing; line coverage
  is 100% for Dart and 98% for the C++ encoder.
- Benchmarks: see [benchmarks/encoder-m1.md](benchmarks/encoder-m1.md).

Limits: the automatic segmenter does not pick Kanji mode for Unicode text
(Kanji works from Shift JIS input), and empty payloads are rejected
(ADR 0005).

## What M2 has verified

- Module roles (finders, separators, timing, alignment, format, version, dark
  module, data with codeword and bit) match the encoder's function modules
  for all 40 versions and the codeword placement bit for bit.
- Geometry: square, rounded, circle, diamond, connected and liquid modules;
  square, rounded, leaf, circle and diamond eyes; separate timing styling; a
  circle silhouette with decoration; integer-only (ADR 0006).
- Path IR round-trips for every style and its parser rejects malformed
  input; about 1.5 million fuzzed IR and geometry inputs found nothing.
- SVG and PDF renders from cairosvg, poppler and Chrome equal the core
  rasterizer at every module centre for all 51 catalogue styles.
- zxing-cpp reads every style inside the envelope; finders drawn as gapped
  modules are outside it. See [benchmarks/geometry-m2.md](benchmarks/geometry-m2.md).

Not yet: logo excavation, gradients and images in exports (M4), the C ABI
and Dart API for geometry (M3).

## What M3 has verified

- C ABI 0.3 ([docs/c-abi.md](docs/c-abi.md)): opaque result buffers, sized
  option structs, status messages, no exceptions across the boundary. Misuse
  tests and about 360,000 fuzzed calls under ASan with leak detection found
  nothing.
- Public Dart API: `QrEncoder`, `QrRenderer`, `QrGeometry` (SVG, PDF,
  raster), `QrStyle`, `moduleRoles`, with isolate variants. Dart output
  reproduces the C++ goldens for path IR, SVG, PDF and raster byte for byte.
- Dart line coverage 100%; the Android library with the full core is
  754 KB on arm64, 16 KB aligned.
- Benchmarks: [benchmarks/api-m3.md](benchmarks/api-m3.md).

## What M4 has verified

- Logo solver (ADR 0015): logos are placed from each Reed-Solomon block's
  budget, never over finders, timing, format or version modules; alignment
  patterns under a logo stay visible. Maximum-size logos decode under blur
  and noise at all 160 version and level pairs.
- `QuailCode` paints cached paths with solid, gradient, image and shader
  brushes, image backgrounds and logos. Codes rendered by Flutter decode in
  widget tests, including gradients and logos.
- Contrast guard (WCAG ratio) for brushes and image backgrounds, with an
  optional white veil; semantics labels by default; repaint boundary and
  scene cache (30 rebuilds, one scene build).
- quail_flutter line coverage 100%; four golden images (compared on macOS).
- Benchmarks and the margin study: [benchmarks/flutter-m4.md](benchmarks/flutter-m4.md).

Not yet at M4: frame and caption helpers.

## What M5 has verified

- Animation (ADR 0016): payload morphs keep shared modules still, shape
  morphs, colour and gradient cross-fades and reveals (fade, scale, ripple,
  wave, typewriter) run from a module field shader; no geometry is rebuilt
  per frame. The settled frame is pixel-identical to the static frame.
- Repeating animations with a floor of 0.8 decode at every phase for
  squares, dots and liquid modules in widget tests, and mid-animation
  frames decode on device (see the benchmark file for which devices).
- Animation ticks repaint only the code layer: in 30 frames the
  background painted once and no widget rebuilt (R9).
- Payloads of 256 UTF-8 bytes or more build in a background isolate.
- Benchmarks: [benchmarks/flutter-m5.md](benchmarks/flutter-m5.md).

Not yet: frame and caption helpers. Styled codes and animation reached
the web in M10.

## What M6 has verified

- `qr_read` (C ABI 0.5) round-trips ASCII, CJK, Hangul, emoji and binary
  payloads at all 160 version and level pairs, reads gray8, RGBA and BGRA
  with padded rows, maps corners back through crop and rotation, and finds
  up to 16 codes per frame (native tests with clang, GCC and ASan).
- Malformed frames and options are rejected before any pixel is read; a
  libFuzzer run of 3.6 million inputs under ASan and UBSan found no crash.
- `QuailReader` decodes on a worker isolate with latest-frame-wins
  back-pressure, runtime pipeline changes and clean shutdown.
- Content parsers and builders round-trip every special character of their
  formats; malformed input becomes `MalformedContent`, never an exception;
  `ContentGuard` flags dangerous schemes, `user@host` tricks, homograph
  hosts, shorteners, bad IBANs and bad Bech32 addresses (ADR 0012).
- quail line coverage 100% over 256 tests.
- A clean 1280 x 720 frame decodes in under 1 ms on a Pixel 7 Pro; the
  library stays within the ADR 0011 size budgets. Details:
  [benchmarks/reader-m6.md](benchmarks/reader-m6.md).

Not yet at M6: EIP-55 and Base58Check address checksums.

## What M7 has verified

- A reproducible generated corpus (693 images: 51 styles under 13
  conditions, plus code-free images) with an evaluation harness.
- The second chance (ADR 0018) reads styled eyes that zxing-cpp misses:
  decode rate 89.4% to 97.9% on the corpus, no wrong payloads, no false
  positives. Its Reed-Solomon decoder handles errors and erasures (12,000
  random blocks at the bound) and the matrix decoder reads all 160
  version and level pairs with injected errors.
- Frame quality and debounced scan hints, calibrated on the corpus.
- Overlay geometry checked on rendered pixels for every rotation, mirror
  and fit combination.
- Details: [benchmarks/reader-m7.md](benchmarks/reader-m7.md).

Not yet: photographed corpus images (need licensed photos), camera and
scanner UI (M8), EIP-55 and Base58Check address checksums.

## What M9 has verified

- A scannability analyzer in the core (`qr_analyze`, `QrAnalyzer`,
  `analyzeScene`): a score, a verdict and the reasons for codewords,
  finders, timing, alignment, format, quiet zone, ink, contrast and module
  size. On held-out codes, 17 of 1329 called ok were not read and 9 of 389
  called failing were read by zxing-cpp.
- A safe envelope (`QrSafeEnvelope`, [docs/safe-envelope.md](docs/safe-envelope.md)):
  every one of 2000 envelope codes reads clean, 1997 after a simulated
  capture; the native test `Envelope.EveryStyleInsideDecodes` reads 240
  envelope images with zxing-cpp and the quail reader. Debug builds warn
  once per style outside it.
- A round-trip verifier on the core rasterizer (`QrVerifier`) and on what
  Flutter paints (`verifyScene`); the gallery shows a badge and a Verify
  action on every code.
- Details: [benchmarks/analyzer-m9.md](benchmarks/analyzer-m9.md).

## What M10 has verified

- `package:quail` compiles for the web: one core layer calls the C++ core
  through `dart:ffi` on native targets and as WebAssembly in the browser,
  with struct layouts checked against the compiler on both (ADR 0023).
- The same `quail` test files pass on the VM (307 tests) and in Chrome
  with dart2js and dart2wasm (301 each): every encoder and geometry golden
  byte for byte, the analyzer, the verifier and the reader.
- On the web `QuailReader` decodes in a Web Worker with its own module
  (about 1.4 ms per frame round trip with dart2js); without Worker support
  it decodes on the main thread at most ten frames a second.
- Without the module (a Content Security Policy without
  `'wasm-unsafe-eval'`) encoding falls back to the pure-Dart encoder and
  codes are drawn as plain squares; shapes, logos and exports report
  `CoreUnavailable`.
- The gallery runs in a browser with dart2js and dart2wasm.
- Not yet: camera scanning on the web, and automated Flutter web tests.
- Details: [benchmarks/web-m10.md](benchmarks/web-m10.md).

Web apps call `Quail.initialize()` once before using quail; Flutter apps
add `quail_web` and call `await QuailWeb.ensureInitialized()` in `main`.

## Building the web assets

`quail_web/assets/quail.js` and `quail.wasm` are build outputs and are not
committed (the reader's worker script is). Build them with Emscripten
7.0.5; pass a folder to build the copy the browser tests load:

```bash
tool/build_wasm.sh
```

```bash
tool/build_wasm.sh quail/test/web_assets
```

## Verifying a change

There is no hosted CI. `tool/verify.sh` is the pipeline: a change is green
when it passes on the machine that made it. Without arguments it runs the
static checks, the native, Dart and Flutter tests and the web build; `all`
adds the sanitizers, fuzzers and the Android and Apple builds. The pinned
tool versions are in [tool/versions.env](tool/versions.env).

```bash
tool/verify.sh
```

## Decisions

See [adr/](adr/README.md). Requirements: `qr-package-session-prompt.md` and
`qr-landscape-research.md`.

## License

Apache-2.0. Third-party components and pinned versions are listed in
[THIRD_PARTY.md](THIRD_PARTY.md).
