# QR libraries for frontend frameworks and mobile: capabilities and open issues

Research date: 2026-11-19. Purpose: ground the requirements for a C++-core, highly dynamic QR renderer for Dart/Flutter.

## Method and caveats

- About 60 repositories across Flutter/Dart, web (vanilla, React, Vue, Angular, Svelte, Solid), iOS, Android, React Native/Capacitor, and three C/C++ cores.
- Repo health (stars, last push, license, open counts) and **open issues with labels and comment counts** came from the ecosyste.ms mirror of GitHub metadata, because github.com issue pages block automated fetching. The mirror was last synced around 30 Oct 2026, so very recent changes may be missing. Issue lists were capped (up to 300 open issues per repo). "Open" counts on GitHub include pull requests.
- Capabilities came from each project's README (22 libraries read in full or in part). Libraries I did not read the README of are rated only on repo health and issues.
- Download counts are npm last-month and pub.dev 30-day figures from the registries.
- Issue themes were found by keyword clustering of titles and labels, then checked by reading the top issues of every generator library. Treat the counts as indicative, not exact.
- Issue bodies were not read; findings rest on titles, labels and comment counts.

## 1. Generator and renderer libraries (what your package competes with)

| Platform | Library | Stars | Last push | Usage | Capabilities (from README) | Notable open issues |
|---|---|---|---|---|---|---|
| Flutter | qr_flutter | 763 | 2024-06 | 2.66M dl/30d, 2338 likes | v1–40, ECC, colors, padding, image overlay, export to image | Dependency conflicts with `qr`/`printing` (#174, #178, #186, #196, #198); cutout for embedded image (#190); broken QR from style position (#194) |
| Flutter | pretty_qr_code | 215 | 2026-07 | 227k dl, 587 likes | Smooth/squares/dots shapes, custom shapes API, gradient brush, embedded image, themes, export image, tween between decorations | Re-rendered every frame under Impeller (#74); SVG/PDF export (#42); export padding (#44, #53); circular QR (#49); rectangular image cutout (#47); `qr` 4.0 update (#71) |
| Dart | qr | 407 | 2026-11 | 5.0M dl | v1–40, ECC, ECI via `QrPayload` | #78 not working on iPhone web |
| Flutter | custom_qr_generator | 20 | 2023-02 | 1.4k dl | Styled QR (same author as QRose) | Abandoned |
| Web | qrcode (node-qrcode) | 8191 | 2024-08 | 162M dl/mo | Canvas/SVG/terminal/PNG output, Node and browser | ESM (#236, 18 comments); center image (#240, 15); set a shape (#237); browser build missing from npm (#346); "data too big" false positive (#293); client vs server output differs (#305) |
| Web/React | qrcode.react | 4297 | 2026-11 | 56.8M dl/mo | SVG + Canvas, ECC levels, `minVersion`, `boostLevel`, `marginSize`, `title` (a11y), `imageSettings` with `excavate` | Different body/eye shapes (#124, 14 comments); round image (#110); canvas not redrawn on browser zoom (#372); >42 chars unscannable report (#402) |
| Web/React | react-qr-code | 896 | 2026-08 | 15.6M dl/mo | Simple SVG, web + RN | Wrong codes for >16 chars (#237); vulnerable dependencies (#213); Vite/TS breakage (#282) |
| Web | qr-code-styling | 2986 | 2026-02 | 4.76M dl/mo | Canvas/SVG, circle shape, dot types, corner square/dot styling, linear/radial gradients on dots/corners/background, image with hidden background dots, PNG/JPEG/WEBP/SVG download, extensions (borders) | SVG with logo breaks in Illustrator (#125, #163); UTF-8/Chinese/Persian codes unscannable (#208); image from URL fails (#94); Safari render edge case (#290); Nuxt/SSR (#69, #150) |
| Web/React | react-qrcode-logo | 600 | 2026-07 | 1.36M dl/mo | Canvas QR with logo, eye radius, excavate | Excavation overlap/over-excavation (#67); SVG output (#12); transparent background (#39) |
| Vue | qrcode.vue | 828 | 2026-11 | 1.46M dl/mo | SVG/canvas, actively maintained | Rounded dots (#80), gradients (#77) requested |
| Vue | vue-qrcode (fengyuanchen) | 1104 | 2022-02 | 138k dl/mo | Wrapper | Stale since 2022 |
| Angular | angularx-qrcode | 513 | 2026-11 | 1.7M dl/mo | Center image, colors, ECC | More customization (#181); center image not showing in Chrome (#206); lags Angular major releases (#270) |
| Angular | ngx-qrcode-styling | 32 | 2025-03 | 8.7k dl/mo | Wrapper of qr-code-styling | Safari (#9); SVG download (#7) |
| Svelte / Solid | svelte-qrcode, solid-qr-code | 54 / 12 | 2024–26 | 27k / 5k dl/mo | Thin wrappers | Very little styling; effectively no styled option |
| Web | qrcode-generator | 2387 | 2026-02 | 31.8M dl/mo | Tiny canvas/img/SVG | "Obfuscated code in your source" (#38, 22 comments); length overflow (#55) |
| Web | qrcodejs | 14319 | 2024-05 | 92k dl/mo | Classic canvas/table QR | Length overflow (#78, 27 comments); non-UTF-8 invalid (#266); `<img>` has no alt text (#257) |
| Web | lean-qr | 61 | 2026-10 | 749k dl/mo | <4 kB, auto-optimal encoding, Unicode and Shift-JIS, canvas/PNG/SVG/text, React/Vue/Web Component wrappers | PNG without canvas (#14), coloring (#15) |
| Web | paulmillr/qr | 375 | 2026-09 | 2.07M dl/mo | Zero-dep, auditable, 5.4 kB gz encoder, ASCII/term/GIF/data-URL/SVG, also decodes | Animated codes feasibility (#13), authenticated dual-layer QR (#22) |
| Web | uqr (unjs) | 790 | 2026-04 | 39.5M dl/mo | Minimal encoder used by frameworks | Almost no issues; no styling |
| Web | qrcode-svg | 483 | 2024-01 | 612k dl/mo | SVG generator | `fs` resolve error in webpack (#11); CSP incompatibility (#8); obfuscated code (#26); emoji (#35); numeric/alphanumeric modes (#13) |
| iOS | EFQRCode | 4754 | 2026-03 | n/a | Watermark/icon "art" QR, CoreGraphics, recognition | Gradient dots (#91), finder-pattern shapes (#68), custom eyes (#160), rounded corners (#158) |
| iOS/macOS | dagronf/QRCode | 726 | 2026-10 | n/a | Most complete native styler: dozens of pixel shapes and eye shapes, solid/linear/radial fills, logo, CGImage/PDF/SVG/CGPath export, SwiftUI/UIKit/ObjC, includes detector; README warns that over-styling can make a code unreadable | Near-zero open issues (good maintenance) |
| Android | QRose | 544 | 2026-10 | n/a | Pure Kotlin, Compose Multiplatform, vector, QR + Data Matrix + Aztec + PDF417 + 1D, 60+ fps claim | Crossfade causes frame drops (#15); PDF417 (#14); logo background (#9) |
| Android/KMP | qrcode-kotlin | 325 | 2026-11 | n/a | Shapes, logo, Android/iOS/JS targets | Blank squares in Compose (#88); logo not centered (#195, #199) or not rendered on Android (#196); shapes on iOS (#128); images large and poorly detected (#141, 26 comments) |
| Android | QRGen | 1506 | 2026-01 | n/a | ZXing wrapper | Maven Central/JitPack availability and checksum failures (#163, #165, #166, #168); custom shapes (#162) |
| React Native | react-native-qrcode-svg | 1177 | 2026-11 | 6.6M dl/mo | SVG, logo, gradient | `react-native-svg/css` resolution (#225, 23 comments); logo not working (#189, #244); `TextEncoder` missing (#233) |
| React Native | react-native-qrcode-styled | 239 | 2025-10 | 962k dl/mo | Piece shapes, liquid/glued effect, eye options, gradient, logo | Logo vanishes on new architecture (#20); `TextEncoder` (#11, #15); Android crash with border radius (#12) |
| React Native | react-native-qrcode-skia | 432 | 2026-10 | 43k dl/mo | Skia path, shapes, eye patterns, gradient children, logo | ECC levels (#3); `TextEncoder` (#4) |

## 2. Scanner libraries (context only, they dominate issue counts)

- **Flutter**: mobile_scanner (2.4M dl/30d; 210 open issues fetched; Android SDK 34 requirement #922 with 42 comments; v7 "unexpected error" #1454; gallery photo scan fails #1500; ML Kit adds 3–10 MB bundled or about 600 KB unbundled; `analyzeImage` and `scanWindow` not on web). qr_code_scanner is stale (last push 2024-07, 60/160 pub points) and has build failures on new Flutter versions; qr_code_scanner_plus is its fork. flutter_zxing wraps zxing-cpp through FFI.
- **Web**: html5-qrcode (453 open issues; iOS PWA camera failures #713 and #820; blurry iPhone 13/14 Pro #679), jsQR (iOS Safari freezes #157, #185; multiple codes #24), zxing-js (150+ open issues; memory leak #391), nimiq/qr-scanner (last push 2024-03), zxing-wasm (20.8M dl/mo, active), barcode-detector polyfill (11.4M dl/mo, active).
- **Mobile**: vision-camera (129 open), react-native-camera-kit (94 open), zxing-android-embedded (126 open, stale since 2024-08), QRCodeReader.swift (stale since 2024-04).

## 2b. Reader findings and prior art

Verified facts that shaped the reader requirements:

- **zxing-cpp v3.1.1 reader options** (read from `ReaderOptions.h`): `formats`, `tryHarder`, `tryRotate`, `tryInvert`, `tryDownscale`, `binarizer` (`LocalAverage`, `GlobalHistogram`, `FixedThreshold`, `BoolCast`), `isPure`, `downscaleThreshold`, `downscaleFactor`, `minLineCount`, `maxNumberOfSymbols`, `validateOptionalChecksum`, `returnErrors`, `textMode`, `characterSet`; `tryDenoise` only under the experimental API flag. Result fields include format, text, content type, ECI flag, orientation, mirrored and inverted flags, symbology identifier, structured-append index/size, EC level and version.
- **flutter_zxing 3.1.1** wraps zxing-cpp over FFI: camera, image file or URL scanning, multiple codes, position points, customizable scanner frame, torch and pinch-to-zoom. It lists Android, iOS, Linux, macOS and Windows, with no web platform, and needs Dart >=3.11.
- **mobile_scanner** (ML Kit/Vision based): `analyzeImage`, `returnImage`, `scanWindow` (not on web), `autoZoom` (Android only), `autoTorch`, lens selection and a "best close-range lens" helper (iOS 15+). ML Kit adds about 3–10 MB bundled or about 600 KB unbundled on Android. Web uses `zxing-wasm` or the `BarcodeDetector` API.
- **Official `camera` plugin family** (pub.dev, 2026-11-19): `camera` 0.12.2 endorses Android (`camera_android_camerax` 0.7.6+1), iOS (`camera_avfoundation` 0.11.1) and web (`camera_web` 0.3.6); `camera_windows` 0.3.1 and `camera_desktop` 2.0.0 (Linux, macOS, Windows) are endorsed too. Real frame-streaming and lens-control coverage per platform still needs checking.
- **Scanner issue themes** (from section 2): platform and SDK brittleness (mobile_scanner#922, qr_code_scanner#744/#751, iOS PWA camera resume html5-qrcode#713 and vue-qrcode-reader#298), reliability on specific phones (html5-qrcode#679, #820), multi-code requests (jsQR#24, zxing-js#346), browser performance and leaks (html5-qrcode#582, jsQR#157/#185, zxing-js#391), unreadable styled or damaged finder patterns (zxing-cpp#1120, #805), UTF-8/CJK payloads (qr-scanner#232, jsQR#214), WASM loading in Nuxt (vue-qrcode-reader#428), and stale projects (qr_code_scanner, nimiq/qr-scanner, zxing-android-embedded).
- **Opportunity:** no library combines a configurable pipeline, quality guidance, styled-code reading, a customizable scanner UI and a matching generator on one deterministic core. Reading the generator's own styled codes reliably is a natural differentiator.

## 3. C/C++ cores

| Library | Stars | License | Notes |
|---|---|---|---|
| zxing-cpp (latest stable v3.1.1; v3.2.0-rc1 pre-release) | 2108 | Apache-2.0 | C++20, no dependencies, writer is zint-based since 3.0, wrappers for Android/iOS/WASM/C. Open: non-compliant finder patterns (#1120), corrupted finder (#805), CocoaPods version lag (#925) |
| libqrencode (last release v4.1.1, 2020) | 3051 | LGPL-2.1 | Mature C encoder. Open: SVG rasterized with gaps (#197), structured-append capacity (#185). LGPL is a poor fit for statically linked app binaries |
| Nayuki QR-Code-generator (v1.8.0, 2022) | 6828 | MIT per project README (verify; mirror shows none) | Small, spec-faithful reference with C++, Rust, Java, JS and more. Optimal segmentation. Good algorithm reference |

## 4. Cross-cutting findings

1. **Styling is the most requested feature and the least consistent.** Open requests exist in nearly every framework wrapper: body/eye shapes (qrcode.react #124), shape (node-qrcode #237), rounded dots and gradients (qrcode.vue #80, #77), customization (angularx #181), circular QR and image cutout (pretty_qr #49, #47), cutout (qr_flutter #190), gradient dots and finder shapes (EFQRCode #91, #68). Only qr-code-styling (web) and dagronf/QRCode (Apple) offer a rich model. No Flutter package covers per-role shapes, gradients, image fills and vector export together.
2. **Logo/image embedding is broken in many places.** RN (#189, #244, #20), Kotlin (#195, #196, #199), Angular (#206), react-qrcode-logo (#67 over/under excavation), qr-code-styling (#94, #143, #163). Libraries pick the excavation area by eye, not from the error-correction budget.
3. **Vector export is weak.** pretty_qr #42, #44, #54; qr-code-styling SVGs failing in Illustrator; react-qr-code #271; EasyQRCodeJS wants a single `<path>` and `viewBox` (#44, #92); libqrencode SVG gaps (#197); qrcode-svg wants JPEG/PDF (#30).
4. **Silent wrong output and capacity errors.** Length overflow (qrcodejs #78, qrcode-generator #55), false "too big" (node-qrcode #293), wrong codes over 16 chars (react-qr-code #237), invalid code instead of an error (EasyQRCodeJS #93), UTF-8/CJK/emoji (qrcodejs #266, qr-code-styling #208, qrcode-svg #35), missing numeric/alphanumeric modes (qrcode-svg #13).
5. **Scannability is unmeasured once a code is styled.** Even zxing-cpp has open issues on non-compliant finder patterns (#1120, #805), and dagronf's README warns about over-styling. No generator ships a built-in scannability check.
6. **Animation is nearly unaddressed.** pretty_qr tweens decorations; QRose cross-fades but drops frames (#15); react-native-qrcode-skia is Skia-based. No library offers payload morphs, module-level transitions, or shader effects that keep the code readable.
7. **Performance under modern renderers.** pretty_qr #74 (full re-render each frame under Impeller), qrcode.react #372 (canvas not redrawn on zoom), qrcode-kotlin #141 (large, complex images).
8. **Distribution and maintenance cause most pain.** The leaders are stale (qr_flutter 2024-06, qrcodejs 2024-05, node-qrcode 2024-08, vue-qrcode 2022). Dependency pinning conflicts (qr_flutter vs `qr` and `printing`). RN: `react-native-svg/css` and missing `TextEncoder` in three libraries. Web: ESM/CJS (#236), SSR/Nuxt (#69, #428, #305), CSP (#8), Safari. Native: Maven/JitPack failures (QRGen), CocoaPods lag (zxing-cpp #925). Distrust of obfuscated source (qrcode-generator #38, qrcode-svg #26).
9. **Determinism across platforms is missing.** node-qrcode #305 reports different, larger output on client vs server. Every platform has its own encoder, so the same input can produce different masks and versions.
10. **Accessibility is rare.** Only qrcode.react exposes a `title`; qrcodejs #257 notes a missing alt text; QRose docs ask for `contentDescription`.
11. **Framework gaps.** Svelte and Solid have thin, low-usage wrappers; Vue's old wrapper is abandoned; Angular lags major releases.
12. **For a C++ core:** flutter_zxing shows that C++ via FFI works in Flutter for decoding; mobile_scanner's web path uses zxing-wasm or BarcodeDetector, which shows the web needs a WASM route because `dart:ffi` is unavailable on the web.

## 5. What this means for the package

- The strongest differentiator is **one deterministic core** that outputs identical codes everywhere, with a rich shape/fill/logo/background model on top.
- Put these in the C++ core: spec-compliant encoder with auto-segmentation, module-role classification, vector path generation, an ECC-budget-based logo solver, a scannability analyzer, and SVG/PDF export.
- Keep drawing in Flutter (Canvas, shaders) with a cached path from the core; animation should run on the GPU without regenerating geometry.
- Make distribution boring: zero runtime dependencies, readable source, Dart build hooks (`hooks` 2.2.0), prebuilt binaries as an option, WASM path for web.

## Sources

Registry and metadata APIs: ecosyste.ms (repos, issues, packages), npm downloads API, pub.dev package/score API. READMEs from raw.githubusercontent.com for the libraries named above. Dart build hooks status from dart.dev/tools/hooks, the dart-lang/native changelog and the pub.dev API (hooks 2.2.0 on 2026-11-19). Release versions of C++ libraries and toolchain from each project's release tags.
