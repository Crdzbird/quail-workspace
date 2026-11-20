# ADR 0022: Scannability analyzer, safe envelope and round-trip verifier

Status: Accepted (2026-11-20)

## Context

R6 asks for three things:

- an analyzer that returns a score and reasons (contrast, quiet zone,
  minimum module size in pixels, finder-pattern integrity, erased-codeword
  budget, shape and gradient risk flags);
- a safe envelope, documented and exposed as an API, whose styles are
  guaranteed by tests to decode, with a warning in debug builds for styles
  outside it;
- a round-trip verifier built on the reader, usable from the gallery, from
  CI and at runtime on request.

Acceptance: a regression suite of styled codes decoded by zxing-cpp, with
the analyzer's false-positive and false-negative rates documented.

What exists today (read from the source on 2026-11-20):

- The core rasterizer (ADR 0007) renders the path IR to an 8-bit coverage
  buffer, integer only, 1 to 64 pixels per module. It knows dark and light,
  not colours.
- The logo solver (ADR 0015) maps hidden modules to codewords per block
  (`solver/blocks.h`) and compares the worst block with half of
  `BlockCapacity`.
- `quail_flutter` measures the worst WCAG contrast of solid, gradient and
  image backgrounds (`brushContrast`, `imageContrast`, `QrContrastReport`,
  guard threshold 3).
- The reader decodes `FrameView`s (`QuailReader.decode`), and
  `render_decode_test.dart` already paints styles with Flutter and reads
  them back.
- `benchmarks/geometry-m2.md` describes an informal envelope: zxing-cpp
  v3.1.1 reads all 94 styled symbols inside it and none of the 8 whose
  finder patterns are drawn module by module with gapped shapes; OpenCV
  reads only square finder frames. `benchmarks/silhouettes-0021.md`: all
  360 silhouette images decode.

## Decision

### Analyzer in the core (`quail/src/analyzer/`)

The analyzer measures the geometry that will actually be drawn, not the
options that produced it, so every style, custom silhouette and logo is
judged the same way. Input: version, ECC level, the module matrix, the
hidden mask (logo excavation, may be empty) and the path IR from
`qr_geometry_build`. It rasterizes the IR at a fixed 8 pixels per module and
runs these checks, each giving a measured value, its threshold and a margin
from 0 (at the failure threshold) to 1 (comfortably inside):

- Module fidelity: the dark coverage of the central area of every module
  cell (the area a sampler reads) is compared with the module's intended
  colour. A module whose centre reads the wrong colour counts as an error.
- Erased-codeword budget: wrong data modules and hidden modules are mapped
  to codewords per block with `CodewordBlocks`. The worst block's load is
  compared with `BlockCapacity` (failure) and half of it (the ADR 0015
  budget, warning).
- Finder integrity: for each finder, the row, the column and both diagonals
  through its centre are run-length scanned on the raster; each must show
  the 1:1:3:1:1 ratio within the tolerance zxing-cpp's detector uses, and
  the separator ring must be light. Timing patterns are checked the same
  way for alternation.
- Quiet zone: the light margin actually measured on the raster, in modules,
  from the symbol edge to the nearest dark pixel or to the outline when a
  silhouette clips the background (ADR 0021).

C ABI 0.8 adds `qr_analyze(version, ecc, modules, hidden, ir, ir_length,
qr_analysis* out)`; `qr_analysis` carries `struct_size`, each check's value,
threshold and margin, and a bit set of risk flags. Integer arithmetic only,
so results are identical on every platform and in WASM.

### Report in Dart (`quail` and `quail_flutter`)

- `QrAnalyzer.analyze(code, geometry, {hidden, contrast, modulePixels})` in
  `quail` returns a `QrScannabilityReport`: `score` (0 to 100, 100 times the
  smallest margin), `verdict` (`ok`, `risky`, `failing`) and a list of
  `QrScanReason`s (check, measured value, threshold, severity). Contrast
  and module pixels are inputs because only the caller knows colours and
  the drawn size.
- `quail_flutter` adds `analyzeScene`, which fills them in: contrast from
  the existing guard (worst case across gradient stops and image samples),
  module pixels from the laid-out size times the device pixel ratio.
- Risk flags that are reported but not measured: inverted polarity (light
  modules on a dark background), custom shader brushes (their contrast
  cannot be measured), concave silhouettes, quiet zone option under the
  ISO/IEC 18004 minimum of 4, motion that has not settled (ADR 0016).
- Thresholds and the margin scale are calibrated once on the regression
  suite (below) and then frozen in code and in this ADR.

### Safe envelope

- `QrSafeEnvelope.check(style, {logo, contrast, modulePixels})` returns the
  list of violations; an empty list means inside. It is a cheap predicate
  on options, so it can run on every build without rasterizing.
- Initial bounds, from the measurements above, to be confirmed or
  tightened by the suite before release:
  - finder frames and balls: square, rounded, circle, diamond balls; drawn
    as data (`EyeShape.asData`) only with gapless data shapes (square,
    connected, liquid at full scale);
  - per-module data shapes at a scale the suite shows to decode (the
    smallest calibrated scale per shape);
  - quiet zone option at least 2 modules, and at least 1 module of
    measured light margin where a silhouette clips the background;
  - logos the solver accepts with a budget of at most 1/2;
  - worst-case contrast at least 3 (WCAG), dark modules on a light
    background;
  - at least the calibrated minimum device pixels per module;
  - any silhouette and outer padding (ADR 0021), settled motion frames.
- The guarantee is a test, not a rate: every style the suite generates
  inside the envelope must decode with zxing-cpp v3.1.1 and with the quail
  reader without the second chance (ADR 0018). One failure fails CI, and
  the envelope shrinks rather than the test being relaxed.
- Debug warning: in debug builds (inside `assert`) `QrRenderer.geometry`
  and the `QuailCode` widget run the check and print the violations once
  per distinct style through a replaceable `quailDebugEnvelope` callback.
  Release builds never run it.
- The README and `docs/safe-envelope.md` list the bounds and the measured
  results behind each one.

### Round-trip verifier

- `QrVerifier.verify(code, geometry, {expected, pixelsPerModule,
  secondChance})` in `quail`: rasterizes with the core, wraps the raster in
  a gray `FrameView`, decodes with the quail reader and compares the bytes
  with `expected`. It returns a `QrVerification` (read, matches, version,
  ECC level, pass that read it, time). It runs on a short-lived isolate
  and never logs the payload.
- `quail_flutter` adds `verifyScene`, which paints the real scene (colours,
  gradients, images, silhouette background) with `toImage` and decodes
  that, so colour problems are caught too.
- Gallery: every showcase gets the analyzer badge and a Verify action. CI:
  the suite below plus the existing render-decode test. Runtime: both
  calls are public. Builds without the reader return `unsupported`.

### Regression suite and rates

- A seeded native suite (`native_test/tools/analyzer_eval.cpp` and a test
  target) generates styled codes across module shapes and scales, eye
  shapes including `asData`, quiet zones 0 to 4, logos from small to past
  the budget, silhouettes, versions 1 to 40 at every ECC level, rendered at
  1 to 8 pixels per module. Contrast and gradients are simulated by mapping
  the coverage buffer to two luminances (or a luminance ramp).
- Ground truth is zxing-cpp v3.1.1 (not part of the product) reading the
  raster. The quail reader with and without the second chance is recorded
  next to it.
- A false positive is a code the analyzer calls `ok` that zxing-cpp cannot
  read; a false negative is one it calls `failing` that zxing-cpp reads.
  `risky` is counted separately. Thresholds are calibrated on one seed and
  the rates reported on a second, held-out seed, so the published rates
  are not fitted to themselves. Calibration aims for zero false positives
  and reports the false negatives that cost.
- Results go to `benchmarks/analyzer-m9.md`. The binary-size cost of the
  analyzer is measured against ADR 0011.

## Consequences

- One more C function and struct (ABI 0.8, appended as before); the
  analyzer ships in the core library, so its size is measured and
  reported.
- The envelope is narrower than what quail's own reader can read (the
  second chance reads gapped finders); it describes what other scanners are
  likely to read, using zxing-cpp as the stand-in.
- The core analyzer judges geometry only; colour judgements come from the
  Flutter layer or from the caller, and a custom shader stays unmeasured.
- Thresholds are frozen numbers; changing one later needs a new
  calibration run and an ADR revision.

## Measured refinements (2026-11-20)

Numbers in `benchmarks/analyzer-m9.md`.

- Ground truth is zxing-cpp reading a code both as rendered (4 pixels per
  module) and after a simulated capture (box blur, noise). Clean renders
  and captures disagree for many styles: blur closes the gaps of finders
  drawn as small modules and also merges thin shapes.
- The analyzer therefore binarizes against a local mean, as zxing-cpp's
  HybridBinarizer does, and measures a sharp and a blurred image, keeping
  the worse value. A fixed threshold called thin dots wrong that zxing-cpp
  reads.
- Finder checks follow zxing-cpp's detector: the 1:1:3:1:1 ratio on the
  row, the column and both diagonals, with deviations in modules rather
  than relative to each run.
- Codewords, format and quiet zone thresholds are policy; finders, timing,
  alignment and ink are calibrated (warn thresholds tightened until at most
  1% of ok codes are not read). Finders, timing and the quiet zone never
  fail on their own, because codes past any finite value were still read.
- The verdict follows the smallest margin, and a check short of its fail
  threshold keeps a margin of at least 1, so rounding never turns a risky
  code into a failing one.
- Envelope bounds that the data moved: rounded finder frames only with
  radii up to 1.5 modules; circle finder frames, diamond and drawn-as-data
  finder balls are outside; the minimum module size is 3 device pixels
  (diamond modules fail at 2); the measured quiet zone may be one module
  where a silhouette clips the corners.
- Contrast: ideal 4.5, warn 3 (the envelope minimum), fail 1.5. Module
  size: ideal 4, warn 3, fail 0.75 pixels.
- Motion is judged on the settled frame the geometry describes; the
  analyzer does not see effects applied while painting.
- The analyzer adds 16,872 to 19,976 bytes per Android ABI; generator-only
  builds stay at 88% to 90% of their ADR 0011 budgets.

## Owner decisions (2026-11-20)

- Approved as written.
- OpenCV is not required: the envelope is defined by zxing-cpp v3.1.1 and
  the quail reader without the second chance; OpenCV results are recorded
  in the benchmark only.
- Debug builds print the violations once per distinct style through the
  replaceable callback; they do not fail an assert.
