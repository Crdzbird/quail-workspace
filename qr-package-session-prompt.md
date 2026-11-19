# SESSION PROMPT: quail, a C++-core dynamic QR generator and reader for Dart and Flutter

> Paste everything below this line into a new session. **Name: `quail`** (confirmed by me; QR → "quail", free on pub.dev on 2026-11-19). Package family: `quail`, `quail_flutter`, `quail_camera`, `quail_web`, `quail_cli`.

---

## 0. How you work in this session

- You are a principal engineer who writes C++20, Dart/Flutter and build tooling. You have the domain knowledge of an expert in ISO/IEC 18004 (QR Code), Reed–Solomon coding, vector geometry, Flutter's rendering pipeline (Skia/Impeller, `CustomPainter`, `FragmentProgram`), `dart:ffi` and Dart build hooks.
- **Zero-hallucination rule.** Never invent an API, flag, package name, version or benchmark number. If you are not certain, check the official docs or the actual code first, or say "unverified" and propose how to verify it. Every number you report must come from a command you ran.
- **Ask before you build.** Your first reply is: (a) a short restatement of the goal in your own words, (b) the questions in section 11, (c) the ADR list you intend to write. Wait for answers before writing code. If I am away, state the most reasonable assumption for each question and proceed.
- Work in small, verified steps. After each milestone report what changed, what you ran and the results. Do not narrate every command.
- Tests come first for the encoder and for every exporter. Do not mark a milestone done with failing tests, skipped sanitizers or unmeasured performance budgets.
- Do not copy code from LGPL or GPL projects. Re-implement from the specification. Reference implementations may inform algorithms only, with attribution, and only if their license allows it (verify each license in the repo before using it).

## 1. Mission

Build `quail`: a Dart/Flutter package family that **generates and reads QR codes**.

- The **generator** renders **highly dynamic QR codes**: custom module and eye shapes, gradient/image/shader fills, background images, logos, vector export, and GPU-driven animation.
- The **reader** decodes camera frames, images and raw pixel buffers through **configurable, pluggable pipelines**, reads styled and imperfect codes, returns geometry and quality feedback, and ships a **fully customizable scanner UI** plus a headless API.

Both run on one **C++20 core** shared by every platform, with a **C ABI** consumed through `dart:ffi` and **Dart build hooks (native assets)**.

The architectural rule that makes this fast: **C++ computes, Flutter paints.** The core produces the code matrix, module roles, vector path geometry, logo solutions, scannability analysis and file exports. Flutter draws the cached geometry with its own Canvas and shaders. Native code never tries to draw onto a Flutter canvas, and no per-module call crosses the FFI boundary on a paint. The reader follows the same rule: **C++ decodes, Flutter shows.** Camera pixels reach native code as raw buffers (for example the Y plane as grayscale) with no per-pixel Dart code; Dart receives only results, geometry and quality metrics.

### Success criteria (measurable, all verified in CI or by recorded benchmark)

1. **Correct:** every generated code decodes to the exact input, checked with the product reader **and at least one decoder that is not part of the product** (verify the license of any test-only tool), across the full matrix of versions 1–40 × ECC L/M/Q/H × all masks × all modes, and across every style inside the declared "safe envelope".
2. **Deterministic:** the same input and options produce byte-identical matrices, SVG and path data on Android, iOS, macOS, Windows, Linux and web. Golden tests prove it.
3. **Fast:** budgets in section 8 are met and reported with the device and build used.
4. **Dynamic:** all features in section 5 work together (e.g. a gradient-filled rounded-shape code over a background image with a logo and a running animation).
5. **Boring to install:** `dart pub add quail` then `flutter run` works on every supported platform without the app developer installing a native toolchain (prebuilt option) and without version-pin conflicts.
6. **Trustworthy:** zero third-party runtime dependencies in the generator, exactly one in the reader (vendored zxing-cpp, see R10), readable (never obfuscated) source, reproducible builds, SBOM published.
7. **Reads reliably:** on a committed, labeled corpus (R25) the reader's decode rate, latency and false-positive rate are measured per preset and device, reported honestly against zxing-cpp alone and (where feasible) the platform detectors, and **never returns a wrong payload for a Reed–Solomon-valid decode**.
8. **Customizable end to end:** every visual layer of the generator and the scanner is replaceable, every pipeline stage of the reader is configurable at runtime, and headless APIs exist for fully custom UIs.

## 2. Evidence base (from a survey of about 60 repositories, Nov 2026)

Treat these as requirements with traceable evidence. Issue references are `owner/repo#number`. The full survey is in `qr-landscape-research.md`.

| ID | What users hit today | Evidence | Requirement |
|---|---|---|---|
| E1 | Styling is the top request and inconsistent across platforms | qrcode.react#124, node-qrcode#237, qrcode.vue#80/#77, angularx-qrcode#181, pretty_qr#49/#47, qr.flutter#190, EFQRCode#91/#68 | R3, R4 |
| E2 | Logo/image embedding breaks, with excavation chosen by eye | react-native-qrcode-svg#189/#244, react-native-qrcode-styled#20, qrcode-kotlin#195/#196/#199, react-qrcode-logo#67, angularx-qrcode#206, qr-code-styling#94/#163 | R5 |
| E3 | Vector export is weak or broken | pretty_qr#42/#44/#54, qr-code-styling#125/#163, EasyQRCodeJS#44/#92, libqrencode#197, react-qr-code#271 | R7 |
| E4 | Silent wrong output, bad capacity errors, UTF-8/CJK failures | qrcodejs#78/#266, qrcode-generator#55, node-qrcode#293, react-qr-code#237, EasyQRCodeJS#93, qr-code-styling#208, qrcode-svg#13/#35 | R1, R2 |
| E5 | Scannability is unknown after styling | zxing-cpp#1120/#805, dagronf/QRCode README warning | R6 |
| E6 | Animation barely exists; cross-fades drop frames | qrose#15, pretty_qr tween only, paulmillr/qr#13 | R8 |
| E7 | Full re-render each frame under Impeller; no redraw on zoom | pretty_qr#74, qrcode.react#372, qrcode-kotlin#141 | R9 |
| E8 | Dependency pin conflicts, stale leaders, install failures | qr.flutter#174/#178/#186/#196/#198, node-qrcode#236/#346, react-native-qrcode-svg#225, QRGen#163–#168, zxing-cpp#925 | R10 |
| E9 | Client and server output differ | node-qrcode#305 | R2 |
| E10 | Hermes/RN `TextEncoder` missing in three libraries; web SSR/Nuxt/CSP | react-native-qrcode-svg#233, qrcode-styled#11/#15, qrcode-skia#4, vue-qrcode-reader#428, qrcode-svg#8 | R10, R11 |
| E11 | Distrust of obfuscated source | qrcode-generator#38 (22 comments), qrcode-svg#26 | R10 |
| E12 | Accessibility almost absent | qrcodejs#257; only qrcode.react has `title` | R12 |
| E13 | Svelte/Solid/Vue/Angular have thin or lagging wrappers | svelte-qrcode, solid-qr-code, vue-qrcode (2022), angularx-qrcode#270 | Out of scope for v1, keep the core usable by wrappers (R11) |
| E14 | Camera and platform brittleness: forced SDK bumps, build failures on new Flutter versions, camera not resuming | mobile_scanner#922 (42 comments), mobile_scanner#1454, qr_code_scanner#744/#751, html5-qrcode#713/#856, vue-qrcode-reader#298 | R14, R21, R23 |
| E15 | Scans fail in conditions other decoders handle: blur, macro lens, inverted codes, photos from the gallery | html5-qrcode#679 (21 comments)/#820, zxing-js#453, mobile_scanner#1500/#1201 | R15, R18, R19 |
| E16 | Multiple codes per frame requested | jsQR#24 (19 comments), zxing-js#346 | R16 |
| E17 | Slow, CPU-heavy, freezing or leaking decoders in the browser | html5-qrcode#582 (21 comments)/#631, jsQR#86/#157/#185, zxing-js#391 | R22, R23 |
| E18 | Stylized or imperfect finder patterns not recognized, even by zxing-cpp | zxing-cpp#1120, #805 | R19 |
| E19 | UTF-8/CJK/base64 payloads read wrongly | qr-scanner#232, jsQR#214/#96 | R13 |
| E20 | Feature gaps by platform and heavy backends | mobile_scanner table (`scanWindow` and `analyzeImage` not on web, `autoZoom` Android only); ML Kit adds 3–10 MB bundled (about 600 KB unbundled); flutter_zxing lists no web platform | R14, R21, R22 |
| E21 | Stale scanners and migration pain | qr_code_scanner (last push 2024-07, 60/160 pub points), nimiq/qr-scanner (2024-03), zxing-android-embedded (2024-08), mobile_scanner#1168 (migration guide) | R10, R24 |

## 3. Non-goals (v1)

- Writing a native camera plugin from scratch. Camera access goes through the official `camera` plugin family behind a `FrameSource` abstraction (R14); do not reimplement CameraX or AVFoundation capture.
- **Generating** barcodes other than QR (Micro QR and rMQR are phase 2, see R1). The reader can decode other formats only as an opt-in `formats` setting backed by the decoder engine; QR is the default and the tuned path.
- Wrappers for React, Vue, Angular, Svelte. Keep the core portable (WASM + C ABI) so they are possible later.
- Reimplementing a general image library. Encoded images (JPEG/PNG/WebP) are decoded by an injected codec: Flutter's codec in `quail_flutter`, `package:image` in `quail_cli`. The core receives vector geometry or raw pixel buffers only.

## 4. Architecture

```
quail/                 Dart package: public API, FFI bindings (ffigen), hook/build.dart
  src/                 C++20 core (hooks compile sources from inside the published package)
    encoder/           segmentation, RS, masks, format/version info, matrix
    roles/             module-role classification
    geometry/          path IR builder (shapes, merged contours)
    solver/            logo / image safe-zone solver
    analyzer/          scannability analysis (uses the reader as verifier)
    reader/            decoder backend interface, preprocessing, detector/sampler, matrix decoder, tracking, quality metrics
    content/           typed payload parsers and builders (URL, Wi-Fi, vCard, EPC, otpauth, ...)
    export/            SVG, PDF (vector), PNG (decide in ADR)
    c_api/             extern "C" surface, versioned, opaque handles
quail_flutter/         Flutter: generator widgets, painters, shaders, animation, scanner UI (QuailScanner, overlays)
quail_camera/          FrameSource adapter on the official `camera` plugin family (keeps `quail` free of a camera dependency)
quail_web/             Web backend (WASM via dart:js_interop) + fallback
quail_cli/             Optional CLI: batch render and export (SVG/PDF/PNG)
quail_gallery/         Example app (live preview, cookbook, perf overlay)
```

- **Repo conventions (mine):** federated packages as flat sibling folders using `path:` dependencies, **no Melos**, VGV conventions, `very_good_analysis`, **100% Dart test coverage**, C++ code formatted with `clang-format` and checked with `clang-tidy`.
- **C ABI rules:** opaque handles; every struct carries `size` and a version; all inputs are UTF-8 or explicit byte buffers with lengths; no C++ exceptions or RTTI across the boundary (compile with `-fno-exceptions -fno-rtti` if the code allows, otherwise catch at the boundary); explicit error codes with a message getter; ownership documented per function (`qr_*_free`); thread-safe for independent handles; `qr_abi_version()` checked by the Dart side at load. Dart frees native memory through `NativeFinalizer`.
- **Geometry transfer:** the core returns a compact binary **path IR** (move/line/quad/cubic/arc/close plus role and group ids) in one native buffer. Dart builds one `ui.Path` per layer, reads it zero-copy where possible (`asTypedList`), and caches it keyed by (payload, style-geometry hash). Painting a frame must not call into native code.
- **Isolates:** generation of large payloads and exports runs in `Isolate.run`; a synchronous fast path exists for small payloads. Document the threshold from measurement.
- **Web:** `dart:ffi` does not exist on the web. Compile the core to WASM (Emscripten) loaded through `dart:js_interop`, and keep a **pure-Dart reference encoder** for fallback and as a differential-test oracle. Write an ADR on whether the pure-Dart path is kept in the release (see question 2).

- **Reader pipeline (C++):** `FrameView` (pointer, width, height, row stride, pixel format: gray8, RGBA8888, BGRA8888, YUV420 planes, plus rotation and mirror metadata) → ROI/crop → optional preprocessing ops → **detector** → **decoder** → result with geometry and quality metrics. Backends sit behind an `IDecoderBackend` interface. Default backend: vendored **zxing-cpp** (Apache-2.0). A second-chance **grid sampler + in-house matrix decoder** (reusing the encoder's tables) handles styled or damaged codes (R19).
- **Threading and transport:** decide in an ADR between (a) a native worker thread with a single-slot "latest frame" mailbox and results delivered to Dart through a `NativeCallable.listener`, and (b) a long-lived Dart isolate that owns the FFI handle. Either way, frame buffers are copied at most once and decoding never runs on the UI isolate.
- **Camera layering:** `quail` (headless, no camera dependency) ← `quail_camera` (adapter on the official `camera` plugin) ← `quail_flutter` (`QuailScanner`, overlays). Anyone can supply a different `FrameSource`.

## 5. Requirements

Each requirement has acceptance criteria. Report status against these IDs. **R1–R12 cover the generator, R13–R25 cover the reader.**

**R1. Encoder (C++).**
- ISO/IEC 18004 QR Model 2, versions 1–40, ECC L/M/Q/H, numeric/alphanumeric/byte/kanji modes, **ECI** (UTF-8 by default for non-ASCII), automatic **optimal segmentation** (dynamic programming over mode switches), automatic mask selection per the spec penalty rules plus a forced-mask option.
- Clear typed errors (e.g. `capacity_exceeded` with the maximum for that ECC and mode); never emit a wrong or invalid code silently.
- Structured append and Micro QR/rMQR are phase 2 behind the same API.
- Acceptance: conformance vectors from the spec; differential tests against at least two independent implementations over millions of random payloads (property-based); fuzzing finds no crashes; boundary tests at each version's capacity.

**R2. Determinism.** Same input → byte-identical matrix and exports on all platforms. No floating-point non-determinism in matrix or path generation (use integer or fixed-point where it matters; document where floats are used and why they are safe). Acceptance: golden files compared across the CI matrix.

**R3. Module and shape system.**
- Module shapes: square, rounded, circle, diamond, and custom `Path` builders; **neighbor-aware variants** (connected/"smooth"/liquid shapes that merge adjacent modules into contours).
- Per-role styling: finder eye frame, finder eye ball, timing, alignment, data, separators; all independently shaped and filled.
- Escape hatch: a callback `styler(row, col, role, neighbors) → ModuleStyle` evaluated in the core-assisted batch path, not per paint.
- Overall code silhouettes (e.g. rounded rectangle, circle) without breaking the data area.
- Acceptance: gallery shows every shape × role combination; geometry goldens.

**R4. Fills, backgrounds and effects.**
- Fill brush per role: solid, linear/radial/sweep gradient, image shader, custom `FragmentProgram` shader.
- Background: color, gradient, image (cover/contain/blend modes/opacity), with an automatic **contrast guard** (measure luminance under modules and warn or adjust when below the threshold).
- Quiet zone control and frame/caption support (simple, optional).
- Acceptance: all combinations render in the gallery; contrast guard has tests.

**R5. Logo and image embedding (ECC-aware).**
- The solver takes a logo bounding shape (rect, rounded rect, circle, arbitrary path) and returns the set of modules to exclude **from the Reed–Solomon budget**, not by eye. For each RS block, the number of affected codewords must stay within a configurable margin of the block's correction capacity (default: at most half of `floor(ecc_codewords/2)` per block, to leave room for blur and print error; tune this default with decode experiments and record the evidence).
- Options: auto-raise ECC when needed, report the largest safe logo size for the current payload, allow a padding ring and an excavation style (square, rounded, circular).
- Must not damage finder, timing, alignment and format/version modules; reject or shrink the logo if it would.
- Acceptance: for every version × ECC, a property test places random logos within the reported safe size and the decoder still reads the code under injected blur/noise.

**R6. Scannability analysis and safe envelope.**
- The analyzer returns a score and reasons: contrast ratio of foreground vs background, quiet zone, minimum module size in pixels, finder-pattern integrity, erased-codeword budget, shape/gradient risk flags.
- A "safe envelope" doc and API: styles inside it are guaranteed by tests to decode; styles outside it return a warning in debug builds.
- **Round-trip verifier** built on the reader (R13): decode the rendered code back and compare. Usable from the gallery, from CI and at runtime on request.
- Acceptance: a regression suite of styled codes decoded by zxing-cpp; documented false-positive and false-negative rates of the analyzer on that suite.

**R7. Export.**
- **SVG:** one `<path>` per fill layer where possible, correct `viewBox`, no external references, images embedded as data URIs, renders identically in browsers, Illustrator and Inkscape (test in at least two).
- **PDF:** vector output.
- **PNG/JPEG/WebP:** produced by Flutter's `toImage` in the app layer; a core PNG writer only if the ADR justifies the size.
- Export padding and quiet zone options.
- Acceptance: render comparison tests between SVG, PDF and the on-screen widget.

**R8. Animation (GPU-driven).**
- `AnimationController`/implicit-animation friendly API: animate color, gradient, shape morph, module-level transitions (fade, scale, ripple, wave, typewriter) and **payload-to-payload morphs** with stable module identity.
- Effects run in shader uniforms or transformed cached layers so geometry is not regenerated per frame.
- Guarantee: the code settles on a **scannable** frame; offer `scannableWhenSettled` checks and a `pauseOnTouch/hold` helper.
- Acceptance: frame-time measurements on Impeller (iOS and Android) and on Skia/web/desktop; no per-frame allocation in steady state (verified with the Flutter timeline).

**R9. Rendering performance.**
- One cached `ui.Path` per layer, `RepaintBoundary` by default, `Picture` caching for static layers, correct repaint rules when only the animation uniform changes. Explicitly test the Impeller issue class seen in pretty_qr#74 (the whole widget re-rendered each frame).
- Respect device pixel ratio and window zoom (qrcode.react#372 class of bug).

**R10. Distribution and supply chain.**
- Dart **build hooks** (`hooks` 2.2.0 and `code_assets` 2.2.0 on 2026-11-19, both requiring Dart `>=3.10`; see section 13 for all pinned versions) with `native_toolchain_c` or `native_toolchain_cmake` (evaluate both in an ADR).
- Offer **prebuilt binaries** (GitHub Releases with checksums, selected by the hook) so app developers need no NDK/Xcode; fall back to a source build. Evaluate third-party helpers (`native_prebuilt`, `prebuilt_code_assets`) but do not depend on young third-party tooling by default.
- Targets: Android (arm64-v8a, armeabi-v7a, x86_64) with **16 KB page-size compatible** linking (verify against current Google Play policy), iOS (device + simulator), macOS, Windows, Linux, Web (WASM).
- Hardening: `-fstack-protector-strong`, `_FORTIFY_SOURCE`, PIE/RELRO, CFI/`-fsanitize` builds in CI, hidden symbols with only `qr_*` exported, stripped release binaries.
- **No third-party runtime dependencies in the encoder/generator.** The reader module vendors exactly one: zxing-cpp (Apache-2.0, pure C++20, no dependencies of its own), behind a build flag so generator-only builds contain none. Check zxing-cpp's CMake options (readers/writers, format selection) in the pinned version to keep the binary small. **No obfuscation**. Reproducible builds, pinned toolchains, SBOM (CycloneDX or SPDX), signed releases.
- Loose, sensible Dart dependency constraints; do **not** depend on the pub `qr` package (it caused pin conflicts for its dependents, E8).
- License: choose permissively (MIT, BSD-3 or Apache-2.0) in an ADR.

**R11. Portability for wrappers.** The C ABI and WASM build are documented well enough that a Svelte, Vue, React or Angular wrapper could use them. No `TextEncoder` or other runtime-specific assumptions in the web/JS glue. The SVG output works under strict CSP (no inline scripts, no external refs).

**R12. Accessibility and DX.**
- `Semantics` label and description by default (what the code encodes, with an option to hide sensitive payloads); documented alt-text pattern for exports.
- Respect reduced-motion settings for animations.
- Errors have actionable messages. Docs include a cookbook, a "scannability guide", and migration guides from `qr_flutter` and `pretty_qr_code` (adapter widgets welcome).

### Reader requirements

**R13. Headless reader API.**
- `QuailReader` (pure Dart + FFI, no Flutter, no camera dependency): `decode(FrameView)`, `decodeImage(bytes)` (via an injected codec), and `Stream<ScanEvent> scan(Stream<Frame>)` with back-pressure (latest frame wins) and cancellation. Options are changeable at runtime without restarting.
- Accepts raw pixel buffers (gray8, RGBA8888, BGRA8888, YUV420 planes with strides, rotation, mirror) with no conversion in Dart.
- Rich result: text, raw bytes, ECI and character-set handling (UTF-8 correct by default; fall back to other character sets only when requested), symbology identifier, QR metadata (version, ECC level, mask, mirrored and inverted flags), structured-append info, corner points, orientation, quality metrics, frame id, timestamp.
- Acceptance: UTF-8, CJK, emoji and binary payloads round-trip against the generator for all versions and ECC levels (E19).

**R14. Sources and camera (flexible input).**
- `FrameSource` interface (start, stop, frames, capabilities such as torch/zoom/focus as optional mixins). Adapters: `CameraFrameSource` in `quail_camera` on the official `camera` plugin, image bytes/file/URL, gallery pick, `ui.Image`, web `MediaStream`, raw buffers.
- On 2026-11-19 `camera` 0.12.2 endorses Android, iOS and web; `camera_windows` and `camera_desktop` list Windows, macOS and Linux. Verify at M0 what each implementation really supports (frame streaming, lens info, resolution control) before promising a platform.
- Camera policy API: resolution and frame rate, auto-torch, tap-to-focus, zoom, and lens selection that prefers a close-focus-capable lens **where the camera plugin exposes it** (verify; E15 shows blurry reads on phones whose default lens cannot focus close).
- Do not force platform SDK bumps beyond what the supported Flutter version needs, and document minimum Android and iOS versions (E14).

**R15. Configurable detection pipeline with profiles.**
- Options map to the decoder's reader options as verified in zxing-cpp v3.1.1: `formats`, `tryHarder`, `tryRotate`, `tryInvert`, `tryDownscale`, `binarizer` (`LocalAverage`, `GlobalHistogram`, `FixedThreshold`, `BoolCast`), `isPure`, `downscaleThreshold`, `downscaleFactor`, `maxNumberOfSymbols`, `characterSet`, `returnErrors`. `tryDenoise` exists only behind the library's experimental API flag. Plus own ops: crop/ROI, rotate, mirror, downscale, contrast stretch, sharpen, invert.
- Presets `fast`, `balanced`, `thorough`, `stillImage`, and **adaptive escalation**: start fast, escalate to costlier passes when finder-like patterns are found but decoding fails, within a per-frame time budget. All changeable at runtime (dynamic).
- Acceptance: documented decode-rate versus time trade-off per preset on the corpus (R25).

**R16. Multi-code and confirmation logic.**
- Return all codes in a frame with selection policies (`first`, `all`, `nearestToCenter`, `largest`, `insideWindow`).
- Cross-frame logic, all configurable: debounce/cooldown, `requireConsecutive(n)` confirmation, dedupe by payload, once versus continuous, per-code lifecycle events (appeared, updated, lost).
- Acceptance: tests with synthetic frames containing 1–16 codes and with jittering sequences.

**R17. Geometry and overlay support.**
- Corner points (source pixels and normalized), orientation and a homography per code, plus **coordinate mapping helpers** from image space to widget space that handle preview fit mode, rotation, mirroring and device pixel ratio (a classic source of misplaced overlays).
- Optional temporal smoothing of corners across frames (configurable filter, off by default for raw access).
- Acceptance: overlay alignment golden tests under all rotations, mirror states and fit modes.

**R18. Quality metrics and guidance.**
- Per-frame metrics: sharpness, contrast, estimated module size in pixels, skew/perspective, brightness and saturation (glare), and a "finder patterns found but decode failed" signal.
- A `ScanHint` stream (`moveCloser`, `moveBack`, `holdSteady`, `moreLight`, `reduceGlare`, `tiltLess`, `tryOtherLens`) with configurable thresholds and debouncing, and a software **zoom suggestion** the controller can apply.
- Acceptance: hint accuracy measured on labeled corpus images.

**R19. Styled, inverted and damaged codes.**
- Read generator output inside the safe envelope (R6): rounded and circular modules, non-square eyes, gradients, background images, logos, plus light-on-dark (inverted) and mirrored codes.
- Second-chance path (E18): when the primary detector fails but finder-like patterns exist, estimate the grid from finder, alignment and timing patterns, **sample module centres** into a canonical bit matrix, and decode it with the in-house matrix decoder. Optionally accept a `StyleHint` from the generator when an app reads its own codes.
- Acceptance: on the generator's styled corpus, report decode rate with and without the second-chance path (target: never worse than the baseline decoder alone); **zero wrong payloads accepted**, because every result is Reed–Solomon validated.

**R20. Content intelligence and builders (customizable).**
- A registry of `ContentParser`s returning typed, sealed results. Built-ins: URL, plain text, Wi-Fi, vCard/MeCard, geo, tel, SMS, mailto, calendar event, EPC/SEPA payment, otpauth, common crypto payment URIs, app deep links. Apps register their own parsers and priorities; unknown content stays raw text.
- Matching **payload builders** on the generator side, so one typed value both generates and reads (`WifiPayload(...)` and so on).
- Optional `ContentGuard` policies (URL scheme allowlist, punycode/homograph and URL-shortener flags, display-versus-target mismatch) returned as advisory results. **No network calls by default**; document the privacy stance.
- Verify each format against its public specification (EPC QR guidelines, Wi-Fi and MeCard conventions, RFC 6350 for vCard, the `otpauth` key URI format) and cite the source in code comments.

**R21. Scanner UI (`quail_flutter`).**
- `QuailScanner` is built from replaceable layers: camera preview (fit, mirror, rotation); **scan window** (rect, rounded rect, circle, any path; fixed, centered, user-draggable, or following the detected code; decoding is restricted to the window on every platform including web); overlay painters (corner brackets, scan line, pulse, polygon highlight, dim outside the window, success morph) driven by the same animation and shader engine as the generator (R8); result feedback hooks (haptics, sound, freeze frame); builders for permission-denied, error, no-camera and loading states; controls (torch, zoom, pinch-zoom, tap-to-focus, lens and camera switch, pick from gallery).
- `ScannerController` exposes every control, and a **headless mode** (no UI) supports fully custom designs.
- Lifecycle: pause in the background, resume with reconnect, handle orientation and permission changes, and handle the web/PWA camera-resume class of bugs (E14).
- Theming: overlays can reuse the generator's shape system.
- Accessibility: announce results through Semantics live regions, offer haptic alternatives, large touch targets, honour reduced motion.
- Acceptance: the gallery shows every layer swapped out; widget and golden tests; a manual device matrix recorded in the repo.

**R22. Reader performance and threading.**
- Zero-copy or single-copy frame transport; use the Y plane directly as grayscale; no per-pixel Dart code; decoding off the UI isolate; **latest-frame-wins** back-pressure; adaptive frame skipping from measured decode time (and thermal or battery signals where the platform exposes them).
- Web: WASM decoder in a Worker with OffscreenCanvas where available, main-thread fallback with throttling (E17).
- Long-run stability: no memory growth in an 8-hour soak test per platform class (E17, zxing-js#391); ASan and LSan clean.
- Binary size: the reader's added size per ABI is budgeted in an ADR and reported, and compared with ML Kit's 3–10 MB bundled cost (E20).

**R23. Platform matrix and robustness.**
- Decide the supported camera matrix in an ADR after verifying the `camera` plugin family's coverage; provide a documented fallback (image picker or file) where no camera exists.
- Web: `getUserMedia`, secure-context and permission handling, iOS Safari/PWA quirks, strict CSP; ship the WASM as a package asset with a configurable URL instead of assuming a fetch path (E14: vue-qrcode-reader#428).
- Android 16 KB page-size compatibility applies to the reader too.

**R24. Pluggable backends.**
- Dart-side `ReaderBackend` and C++-side `IDecoderBackend` interfaces. The default is the C++ backend. Document how an extension package could wrap a platform detector (ML Kit, Vision, `BarcodeDetector`) with the same result model. Not implemented in v1.

**R25. Reader evaluation.**
- Build a **labeled corpus** with license and permission recorded per image: ISO vectors, generator output across the safe envelope, and photographed codes (blur, motion, glare, low light, perspective, small, dense, curved surfaces, damaged, screen-displayed, inverted, busy backgrounds). Use public datasets only after verifying their licenses (paulmillr/qr cites BoofCV photo vectors; verify availability and license first).
- Metrics: decode rate, time to first decode, per-frame latency (p50/p95), false-positive rate, per preset and per device. Any wrong payload returned for a Reed–Solomon-valid decode is a release blocker.
- Compare against zxing-cpp alone and, where feasible, against the platform detectors on the same still images. Report the results honestly, including where the reader loses.

## 6. Testing and quality gates

- **Dart:** 100% line coverage, `very_good_analysis` clean, golden tests for painters (per platform where rendering differs), widget tests for semantics and reduced motion.
- **C++:** unit tests, property-based tests, **libFuzzer** on the encoder, SVG/PDF writers and the C ABI entry points, **ASan/UBSan/TSan** runs in CI, `clang-tidy` clean, coverage report (target ≥ 95% on the core).
- **Differential testing:** against at least two independent encoders and decoders, over random and adversarial payloads (empty, 1 byte, max capacity at every version/ECC, mixed scripts, emoji, invalid UTF-8, large binary).
- **Scannability regression suite:** a committed corpus of styled codes decoded by an independent decoder, run in CI.
- **CI matrix:** Linux, macOS, Windows hosts; Android and iOS builds; web (WASM) build; run integration tests on at least one real or emulated Android and iOS target.
- **Reader tests:** fuzz the reader entry points with malformed frame buffers (wrong stride, size mismatch, zero size, huge dimensions), ASan/UBSan runs on the corpus, an 8-hour soak test, and the labeled corpus in CI (R25).
- **Security review pass** before 1.0: ABI misuse (null, zero-length, oversized, double free, use after free), integer overflow in size computations, resource limits (reject payloads/exports above documented caps), malicious image/path input.

## 7. Repo and process

- Create an `adr/` folder. Write short ADRs for each decision in section 10 before implementing it.
- Conventional commits; one milestone per branch; CHANGELOG per package.
- Keep `README` honest: list limitations, supported platforms, and the safe envelope.

## 8. Performance budgets (targets to validate, then report real numbers)

Define these as targets, measure on named devices, and record results in `benchmarks/`:

- Encode, version 10-H payload, mid-range Android: target a few milliseconds or less, desktop sub-millisecond. Report p50/p95.
- Encode, version 40, worst case: target well under a frame budget on desktop.
- Path build + `ui.Path` creation for a styled code: target under one frame (8.3 ms for 120 Hz) on a mid-range phone, and cache hits cost near zero.
- Steady-state animation: frame build + raster within budget on Impeller; no allocation per frame.
- Binary size: set an explicit per-ABI budget in an ADR (stripped), and track it in CI so regressions fail the build.
- Memory: report peak native memory for version 40 and for the largest export.
- Reader latency: decode of a 1280×720 grayscale frame with one clear QR code, p50/p95 on named devices (target: a few milliseconds up to low tens of milliseconds on a mid-range phone; validate). Time to first decode for a steady, in-focus code (target: well under half a second; validate). Report CPU use during continuous scanning and the reader's added binary size per ABI.

## 9. Milestones

| M | Deliverable | Exit criteria |
|---|---|---|
| M0 | ADRs, repo skeleton, CI skeleton, spike: hook builds a hello-world C++ asset (with vendored zxing-cpp linked) on Android, iOS and desktop, and a WASM build loads in a web app; verify `camera` plugin coverage | Hook builds on all targets; decisions recorded |
| M1 | Encoder + conformance + fuzzing + pure-Dart oracle | R1, R2 acceptance met |
| M2 | Roles + path IR + SVG/PDF export | R3 geometry, R7 acceptance met |
| M3 | C ABI + FFI bindings + Dart core API + isolates | ABI tests, leak checks with sanitizers |
| M4 | Flutter generator widgets: shapes, fills, backgrounds, quiet zone, logo solver | R3, R4, R5 acceptance met |
| M5 | Animation and shader effects | R8, R9 measured on Impeller and Skia |
| M6 | Reader core: `IDecoderBackend`, vendored zxing-cpp, `FrameView` formats, headless API, result model, presets, multi-code, content parsers and builders | R13, R15, R16, R20 acceptance met |
| M7 | Reader intelligence: geometry and tracking, quality metrics and hints, styled-code second-chance path, corpus and evaluation harness | R17, R18, R19, R25 acceptance met |
| M8 | Camera and scanner UI: `FrameSource`, `quail_camera`, `QuailScanner`, overlays, controller, lifecycle | R14, R21, R23 (native) acceptance met |
| M9 | Scannability analyzer + safe envelope, using the reader as verifier | R6 acceptance met |
| M10 | Web backend (WASM) for generator and reader, including Worker decoding | Same goldens pass on web; R22/R23 web criteria met |
| M11 | Performance and hardening pass, soak tests, security review, SBOM, signed prebuilts | Budgets met; review findings closed |
| M12 | Gallery app, docs, migration guides (qr_flutter, pretty_qr_code, mobile_scanner), publish | Dry-run publish clean; docs reviewed |

## 10. Decisions to record as ADRs (propose, then wait for my approval)

1. Package name (`quail`, confirmed), license and minimum Dart/Flutter SDK.
2. Web strategy: WASM-only vs WASM + pure-Dart fallback.
3. `native_toolchain_c` vs `native_toolchain_cmake`; prebuilt binary distribution mechanism.
4. Path IR binary format and versioning.
5. Integer/fixed-point strategy for determinism.
6. PNG in core or Flutter only.
7. Decoder backend: vendored zxing-cpp (recommended for v1) vs in-house detector; scope of the in-house matrix decoder for styled codes.
8. Reader threading and frame transport: native worker thread vs long-lived isolate.
9. Camera strategy: `camera` plugin family behind `FrameSource`; supported platform matrix.
10. Content parser design (sealed types, registry, priorities) and the `ContentGuard` policy model.
11. Default reader formats (QR only by default; others opt-in) and their binary-size impact.
12. Whether Micro QR and structured append ship in v1 (generator and reader).
13. Whether to also provide a Go bridge (my C++ libraries such as cipherbird have Go bridges).
14. Binary size budget per ABI, generator and reader separately.

## 11. Questions to ask me before you start

1. Name is confirmed as `quail`. Check that the GitHub repo name and the `quail*` package names are available, and flag any trademark conflict you find.
2. Is Flutter web a supported v1 target (generator and reader)? If yes, do you keep a pure-Dart fallback in the release?
3. Minimum supported Flutter/Dart versions and platforms? Should desktop be v1?
4. Reader: is it acceptable to vendor zxing-cpp as the single runtime dependency of the reader (recommended: far less schedule risk), or must the reader be fully in-house?
5. Reader formats: QR-only by default with other formats as opt-in, or a QR-only build?
6. Which camera platforms must work in v1 (Android, iOS, web, macOS, Windows, Linux)?
7. Which typed payloads matter most for v1 (Wi-Fi, vCard, EPC/SEPA, otpauth, calendar, others)?
8. Micro QR, rMQR and structured append: v1 or later?
9. Do you want a Go bridge in v1?
10. Any brand or design constraints for the gallery and scanner UI?

## 12. Your first reply must contain

1. Your understanding of the goal in five lines or fewer.
2. Answers or assumptions for section 11, as a short list.
3. The ADR titles you will write first, the order of M0 tasks, and the results of the version re-check from section 13 (flag anything that moved since 2026-11-19).
4. Risks you see that are not already listed (be specific).

Then wait for my go-ahead.

## 13. Pinned versions (verified 2026-11-19; re-verify at M0, then pin exactly)

Run a version check at the start of M0 and record the results in `THIRD_PARTY.md` and the SBOM. The numbers below were true on 2026-11-19. They come from the project's release tags and pub.dev; I did not check Android NDK, Xcode or the Flutter/Dart stable channel, so look those up too.

**C/C++ libraries**

| Component | Pin | Date | Decision |
|---|---|---|---|
| zxing-cpp (Apache-2.0) | **v3.1.1** (stable) | 2026-07-29 | Dev/test decoder and optional verifier only. `v3.2.0-rc1` (2026-11-13) exists: do not ship a release candidate; re-check at M6 |
| zint | 2.16.0 | 2025-12-19 | Do not use; zxing-cpp's writer backend, and the core has its own encoder |
| libqrencode (LGPL-2.1) | v4.1.1 | 2020-09-28 | **Do not use** (LGPL, no release since 2020). Good only as an independent test oracle run outside the shipped artifact |
| Nayuki QR-Code-generator | v1.8.0 | 2022-04-17 | Algorithm reference and differential-test oracle only; verify the license text in the repo before relying on it |
| miniz | 3.1.1 | 2026-02-03 | Only if ADR 6 puts PNG in the core (zlib 1.3.2, 2026-02-17, is the alternative) |

**Toolchain and test tools**

| Tool | Pin | Date |
|---|---|---|
| CMake | 4.5.0 | 2026-11-12 |
| Emscripten | 6.0.13 | 2026-10-16 |
| LLVM/Clang (clang-tidy, sanitizers, libFuzzer) | 23.1.4 | 2026-10-20 |
| GoogleTest | v1.18.0 | 2026-08-10 |
| Google Benchmark | v1.10.0 | 2026-10-14 |

**Dart/Flutter tooling (pub.dev)**

| Package | Version | Min Dart SDK |
|---|---|---|
| `hooks` | 2.2.0 | >=3.10 |
| `code_assets` | 2.2.0 | >=3.10 |
| `native_toolchain_c` | 0.19.6 | >=3.10 |
| `native_toolchain_cmake` | 0.3.2 | >=3.10 |
| `ffigen` | 23.0.0 | >=3.10 |
| `ffi` | 2.2.0 | >=3.7 |
| `test` | 1.33.0 | ^3.11 |
| `very_good_analysis` | 11.0.0 | **^3.13** |
| `native_prebuilt` / `prebuilt_code_assets` (evaluate only) | 0.5.0 / 0.1.2 | >=3.10 |
| `camera` (endorses Android, iOS, web) | 0.12.2 | verify |
| `camera_android_camerax` / `camera_avfoundation` / `camera_web` | 0.7.6+1 / 0.11.1 / 0.3.6 | verify |
| `camera_windows` / `camera_desktop` (Windows; Linux, macOS, Windows) | 0.3.1 / 2.0.0 | verify |
| `image` (for `quail_cli` and headless image decoding) | 4.13.1 | verify |

Prior art to study but not depend on: `flutter_zxing` 3.1.1 (zxing-cpp over FFI; lists Android, iOS, Linux, macOS and Windows, no web; requires Dart >=3.11) and `mobile_scanner` (ML Kit/Vision based).

Consequence: adopting `very_good_analysis` 11 means the whole workspace needs Dart `^3.13`. Decide the minimum SDK in ADR 1 with that in mind (a published package can lint with an older `very_good_analysis` while supporting a lower SDK).

**Rules**
- Fetch C++ dependencies by exact tag **and** commit hash (CMake `FetchContent` with `GIT_TAG` + verification), vendor them for reproducible builds, and list them in the SBOM.
- Add a scheduled CI job that reports newer releases of every pinned component weekly, and fails the build if a pinned dependency has a published security advisory.
- Never ship a pre-release (`-rc`, `-beta`) of a dependency in a release build.
