# Changelog

## 1.0.0

- `QuailCodeDiff` draws a code with changed or mismatched modules
  highlighted (ADR 0089).
- `QuailXray` paints an annotated X-ray of a code with a legend, codeword
  order and mask (ADR 0088).
- `QuailScreenCode` alternates the frames of an invisible screen code on
  every display refresh, only at 80 frames a second or more, and never
  starts by itself (ADR 0086).
- `StickerGuard` runs the sticker-swap check of ADR 0074 on a live
  scanner, once for each new payload it reads.
- `QuailWatermarkCode` paints a watermarked code (ADR 0078).
- `QuailColorLayers` paints a colour-layered code (ADR 0077).
- `QuailDataStream` shows the frames of a `QrDataStream` in a loop at a
  chosen rate (ADR 0076).
- Anchored overlays: `QuailAnchor` pins a widget onto the code in the live
  camera view with a perspective matrix from the code's corners, smoothed
  across frames; `anchorMatrix` and `AnchorSmoother` are public too (ADR
  0073).
- `QuailNestedCode` draws a nested code (ADR 0071).
- Fingerprint art: `fingerprintArt` and `QuailFingerprint` draw colours,
  module shape, eyes and gradient from a hash of the payload, so a swapped
  code looks different; a hint for people, not security (ADR 0066).
- Picture codes: `QuailPictureCode` (ADR 0064).
- `QuailMicroCode` draws Micro QR codes (ADR 0063).
- Code designer: `QuailDesigner`, `QuailDesign` and `designVerdict` (ADR
  0060).
- Motion exports: `codeGif` and `QrMotionGif`, with every frame read back
  (ADR 0059).
- `QuailSymbol` draws an already encoded `QrCode` (ADR 0056).
- Rotating ticket codes: `QuailRotatingCode` (ADR 0055).
- Brand kit: `brandFromLogo` and `QuailBrand` (ADR 0052).
- Full exports: `codeSvg` and `codePdf` with gradients and the logo
  (ADR 0051).
- Custom shapes: `QuailGlyphCode` and `glyphFromPath` (ADR 0050).
- `QuailLogo.swissCross` and `QrIcon.swissCross` for Swiss QR-bills
  (ADR 0049).
- Scan from anywhere: `scanImage` reads codes from any encoded image
  (ADR 0045).
- Batch scanning: `ScanBatch` collects a scanner's codes (ADR 0044).
- Preset library: `QrPresets` and `QrPreset`, 50 tested looks (ADR 0042).
- Accessible scanner: hints are spoken for screen reader users,
  `ScannerFeedback.speakHints` (ADR 0041).
- Codes that fit the app: `QuailTheme`, `QuailThemeData`, and drawn icons
  with `QrIcon`, `IconImage` and `QuailLogo.icon` (ADR 0040).
- The scanner zooms and lights by itself when `QrHintPolicy.autoZoom` and
  `autoTorch` ask for it (ADR 0038).
- Colour-blind checks: `QrColorVision`, `simulateColorVision` and
  `colorVisionContrast` (ADR 0037).
- Localized scanner: `ScannerStrings` and `ScanHintStrings` in six languages
  (ADR 0036).
- Display mode: `QuailDisplay`, `DisplayBrightness` and `codePng` (ADR 0035).
- Words carved into codes: `QuailLogo.text` and `TextImage` (ADR 0034).
- `fixContrast` and `fixBrushContrast` fix colours to a contrast ratio
  (ADR 0033).
- First stable version. The public API holds until 2.0 (ADR 0032).
- Breaking:
  - `QrBackground` is `QuailBackground`; `QuailBrushes.layers` and `of` are
    `fills` and `fillOf`.
  - `PermissionDenied` and `NoCamera` are `CameraPermissionDenied` and
    `CameraMissing`.
  - `ScannerController.state`, `frame` and `hints` are `ValueListenable`s.
  - `QrBrush` and `ScannerOverlay` are abstract classes.
  - Moved out of the public API: `moduleDelay`, `moduleProgress`,
    `moduleLook`, `buildLayerPath`, `windowCrop`, `sceneModulePixels` and
    `backgroundBuildBytes`. The scannability checks are the
    `QrEffectScannability` extension on `QrModuleEffect`.
- `QuailCode` needs no `Directionality` above it, and prints an encoding
  failure once in debug builds when it has no `errorBuilder`.
- The web build no longer imports `dart:isolate`, so pub.dev lists the web.

## 0.1.0-dev.2

- Logos look part of the code (ADR 0031). `QuailLogo` measures where its
  image shows and the modules wrap the artwork (`followArtwork`, on by
  default) instead of leaving its whole box empty.
- `QuailLogo(tint: true)` paints a one-colour logo in the data brush, so
  it takes the code's colour or gradient.
- A share logo avoids codes where an alignment pattern would sit on top of
  it, shrinking to no less than 85% of its size when that helps, and its
  box snaps to the module grid.

## 0.1.0-dev.1

- First version for pub.dev: a README, an example, topics and a
  screenshot. Depends on `quail` by version. Nothing changes in the API.
- The version jumps from 0.0.11 to match `quail`.

## 0.0.11-dev.0

- Built on quail 0.1.0-dev.0: codes, random looks and contrast checks are
  computed several times faster, and a scanner with
  `QrReadPipeline.styled` takes about 5 ms instead of 31 to 45 ms for a
  frame without a code. Nothing changes in the API or in what is drawn.

## 0.0.10-dev.0

- `'text'.toRandomQuailCode(seed:, options:, logo:)` (`QuailRandomText`)
  draws a random look; `QrRandomLookPaint` maps a `QrRandomLook` to
  brushes, a background and a `QuailCode`.
- Pattern styles (ADR 0029) paint like any other layer; a `QuailCode`
  with a `QrStyle.pattern` needs nothing new.
- `WindowShape.fromEye` follows the ADR 0030 eye shapes: a squircle
  window for squircle frames, a circle for flower and petal balls.
- The scanner no longer stops on a camera frame where the detector finds
  two finder patterns at the same point; the fix is in quail's reader.
- The module shader returns once per function and samples its texture
  outside any branch, so `flutter build` no longer warns that it may not
  compile on Windows (flutter/flutter#190809); what it draws is unchanged.

## 0.0.9-dev.0

- `PaletteBrush(colors)` paints each module of a palette layer in its
  slot's colour; the contrast guard and `analyzeScene` judge its worst
  colour. Motion effects draw palette layers in the first colour.

## 0.0.8-dev.0

- Figures (ADR 0025): `silhouetteFromPath` merges every contour of the
  path first, so a figure drawn from overlapping parts works, and the code
  goes to the figure's widest spot. Scenes, logos and transitions follow a
  code placed off centre.
- Bar and chain modules paint and read back; chain layers fill with the
  non-zero rule.
- A logo sized with `QrLogo.share` keeps its share: the widget picks the
  smallest version and level where it fits instead of shrinking it.
- Changing a silhouette's placement, decoration pattern or ring band now
  rebuilds the scene; ring codes paint and read back.
- Gradient brushes with more than two colours and no stops paint with
  evenly spaced stops instead of throwing.

## 0.0.7-dev.0

- Seamless silhouettes paint and read back (`SilhouetteFit.seamless`),
  with the decoration clipped to the outline, also during transitions.

## 0.0.6-dev.0

- Runs on the web (ADR 0023): scenes build inline there, and without the
  core `QuailCode` draws plain square modules without the logo and says so
  once in debug builds.

## 0.0.5-dev.0

- `analyzeScene` judges a scene as drawn: brush and gradient contrast,
  device pixels per module, inverted colours and unmeasured brushes.
- `verifyScene` paints a scene with its colours and reads it back.
- `QuailCode` reports, in debug builds, a logo or colours outside the safe
  envelope.

## 0.0.4-dev.0

- Backgrounds take the code's outline (`QrBackground.shape`, ADR 0021);
  image backgrounds are clipped to it.
- `silhouetteFromPath` turns any Flutter `Path` into a custom outline.
- Scanner: `WindowShape.fromOutline` matches a scan window to a generated
  code's outline; `ScanWindow.margin` reads a little beyond the drawn
  window.

## 0.0.3-dev.0

- M8 scanner (ADR 0019, 0020): `QuailScanner` with replaceable layers
  (preview, scan window, overlays, controls, state views, feedback) and a
  headless `ScannerController` (state, frames, events, hints, pause,
  resume, freeze, pipeline and policy changes, image reading, app
  lifecycle).
- `ScanWindow` (rectangle, rounded, oval, any path, or a generator eye
  shape; fixed, centred, draggable or following the code); decoding is
  cropped to the window.
- Overlays: `DimOutside`, `CornerBrackets`, `ScanLine`, `Pulse`,
  `CodeOutline` and `SuccessMorph`, still under reduced motion.
- `PreviewSource`, `PreviewGeometry`, `ScannerFailure` and `ScannerState`;
  `decodeImageBytes` for image picks; `FakeFrameSource` in
  `package:quail_flutter/testing.dart`.
- No camera, picker, audio or design-system dependency.

## 0.0.2-dev.0

- M5: animation (ADR 0016). `QuailMotion` on `QuailCode` animates payload
  morphs with stable module identity, shape morphs, colour and gradient
  cross-fades and reveals; `QrModuleEffect` with fade, scale, ripple, wave,
  typewriter and random orders, a scannable `floor` for repeating
  animations, `pauseOnTouch`, `hold` and reduced-motion support.
- A module field fragment shader (`shaders/quail_modules.frag`) draws
  per-module transitions from uniforms; no geometry is rebuilt per frame.
- `scannableWhenSettled`, `scannableThroughout` and the Dart mirror of the
  shader model (`moduleDelay`, `moduleProgress`, `moduleLook`).
- The background is painted in its own repaint boundary; animation ticks
  repaint only the code layer.
- Payloads of `backgroundBuildBytes` (256) UTF-8 bytes or more build in a
  background isolate (`buildInBackground`, `buildSceneInBackground`).
- Brushes, `QuailBrushes` and `QrBackground` compare by value, so equal
  non-const inputs no longer repaint.
- Breaking: `contrastThreshold`, `adjustContrast` and `onContrastReport`
  moved into `contrast: QrContrastGuard(...)`.

## 0.0.1-dev.0

- M4: `QuailCode` widget with cached geometry, `QuailPainter`, brushes
  (solid, linear, radial, sweep, image, shader), `QrBackground`, `QuailLogo`
  with automatic error correction raise and shrink, contrast guard for
  brushes and image backgrounds, semantics labels.
