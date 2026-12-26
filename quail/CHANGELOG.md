# Changelog

## 1.0.0

- Tiling patterns: `tilePattern` repeats one or more codes as a seamless
  square or brick tiling; `tileSvg` writes an SVG pattern and `tileRaster`
  draws any offset, turned crop of it (ADR 0091).
- Sound twin: `QrSoundTwin` turns a payload into a short FSK sound with
  Reed-Solomon and a CRC-16, written as WAV bytes for any player, and
  `readSoundTwin` decodes recordings with noise, echo, a delayed start and
  up to 6% speed error (ADR 0090).
- Code diff: `QrCodeDiff` lists the modules changed between two codes, by
  part; `checkProof` compares a photo of a printed proof with the expected
  code and lists misprinted modules (ADR 0089).
- X-ray view: `QrXray` classifies every module of a code: patterns, format
  and version information, and data and error correction codewords with
  block, order, bit and mask (ADR 0088).
- Code restoration: `restoreCode` rebuilds a clean replacement from a
  photo of a damaged code at the read version, level and mask, identical
  module for module when the original's segments are among those tried
  (ADR 0087).
- Invisible screen codes, simulated only: `screenFrames` makes two frames
  that average to the background, `screenLevels` refuses a luminance swing
  of `maxScreenSwing` (0.1) or more, `QrScreenCamera` simulates a
  rolling-shutter camera and `readScreenCode` reads its captures (ADR
  0086).
- Overlay codes: `overlayCode` splits a code into two transparent prints
  by visual cryptography, each uniform noise alone; `overlaySvg` writes
  them for film with alignment crosses, and `readOverlay` reads a stack
  (ADR 0085).
- Phone test card: `testCardSvg` and `testCardPdf` print an A4 chart of
  codes that get smaller, fainter, more blurred and more styled;
  `QrCardLimits` turns the payloads a phone read into its limits, and
  `scanTestCard` simulates a phone (ADR 0083).
- Paper backup: `QrPaperBackup` prints a file across pages of codes with
  Reed-Solomon parity pages, and `QrBackupRestorer` rebuilds it from codes
  read in any order, even with a whole page lost; every code carries a
  header with a CRC-32 (ADR 0082).
- Colour-in codes: `QrColorInPage` prints a light grid with the cells to
  colour marked and the finder patterns pre-filled; `checkColoring` reads
  a photo of the coloured page and names the cells still to colour and
  those coloured by mistake (ADR 0081).
- Craft patterns: `brickPlan` turns a code into toy brick plates with a
  parts list, `stitchChart` into a cross-stitch chart with stitch count,
  floss and finished size, and `blockCsv` and `blockJson` into a grid for
  block games; each has a preview of the built piece that quail reads back
  (ADR 0080).
- Hidden watermark: `watermarkCode` hides a few bytes in corner notches on
  dark data modules, and `readWatermark` reads them back through the
  module grid, checked by CRC-16; standard decoding is unchanged (ADR
  0078).
- Colour layers: `colorLayers` puts three codes in one symbol, the first
  in luma for any scanner and two in chroma; `readColorLayers` reads all
  three and `colorLayersSvg` exports them (ADR 0077).
- Data streams: `QrDataStream` sends a file as an endless LT fountain code
  of binary frames, and `QrStreamReceiver` rebuilds it from frames in any
  order, with repeats and losses, checked by CRC-32 (ADR 0076).
- Sticker-swap warning: `QrStickerCheck` warns when a photographed code
  seems stuck over another one, with a risk from 0 to 1 and its
  `QrStickerReason`s; tuned on synthetic images only (ADR 0074).
- Scan doctor: `diagnoseScan` explains why a photo of a code fails to
  read, or how close it is to failing, as a ranked list of `QrFinding`s,
  each with its evidence and a plain fix (ADR 0072).
- Nested codes: `nestCodes` puts a small code in the centre of a level H
  code, so the outer link reads from far away and the inner one up close
  (ADR 0071).
- Curved and angled codes: `warpCode` pre-warps a code for a cylinder
  (`QrCylinderWarp`) or for a floor or wall seen at an angle
  (`QrAngledWarp`) (ADR 0070).
- Compressed payloads: `compressPayload` and `expandPayload` pack text,
  JSON, contacts and Wi-Fi codes with built-in `QrDictionary` dictionaries
  behind a fallback link, and `CompressedParser` reads them as their
  expanded content (ADR 0068).
- Tactile codes: `tactileMesh` and `tactileStl` build a 3D-printable
  raised code with a Grade 1 braille label and an orientation mark;
  `brailleCells` writes Grade 1 braille (ADR 0067).
- Eco codes: `ecoCode` finds the module shape and scale that use the least
  ink while the analyzer still scores the code safe with a margin, and
  `inkCoverage` measures a styled code's ink (ADR 0065).
- Picture codes: `pictureCode` and `QrPicture` draw a picture into the
  modules as a checked halftone (ADR 0064).
- Micro QR and rMQR: the reader reads both, and `encodeMicro` and
  `QrMicroCode` write Micro QR (ADR 0063). C ABI: format bits 2 and 4 now
  read instead of returning `QR_ERR_UNSUPPORTED`.
- Print grading: `gradePrint`, `QrPrintGrade` and `QrGrade` (ADR 0062).
- Maker exports: `moduleOutlines`, `outlineSvg`, `outlineDxf`, `codeMesh`
  and `codeStl` (ADR 0057).
- Split codes: `splitCodes` writes structured append sequences and
  `QrSplitAssembler` joins them (ADR 0056).
- Smart placement: `placeCode` and `QrPlacement` (ADR 0053).
- Custom shapes: `QrGlyph`, `QrGlyphIssue`, `glyphPolygons` and `glyphSvg`
  (ADR 0050).
- Payment and device codes: `EmvMerchantContent` and `EmvCodes` (Pix,
  PromptPay), `UpiPaymentContent`, `SwissQrBill`, `MatterSetupContent`
  (ADR 0049).
- Scan simulator: `simulateScan`, `QrCondition` and `QrSimulation` (ADR
  0048).
- Damage map: `QrDamageMap` weighs every module, and `scratchTest`
  scratches a code until it stops reading (ADR 0047).
- Content actions: `actionsFor`, `QrAction`, and `QrLinkCheck` link safety
  previews (ADR 0046).
- Batch scanning: `QrBatch` and `QrBatchEntry`, with CSV export safe for
  spreadsheets (ADR 0044).
- More symbologies: `compiledFormats()`, `QrReadOptions.withFormats` and
  `QrReadPipeline.withFormats` (ADR 0043).
- Smaller codes: `QrPayloadOptimizer` and `QrPayloadSuggestion` (ADR 0039).
- `QrHintPolicy.autoZoom` and `autoTorch` (ADR 0038).
- `QrStyleFixer` fixes a risky style with the smallest changes it finds,
  until the analyzer says ok, and lists them (ADR 0033).
- `QrPrintCheck` and `QrCamera` size prints for a scanning distance.
- First stable version. The public API holds until 2.0 (ADR 0032).
- Breaking:
  - `TrackedCode` is an immutable snapshot, and `ScanHintAdvisor.zoom` is
    read only.
  - `QrContent` is an `abstract base class` apps may extend; a `switch`
    over it needs a default case.
  - Moved out of the public API: `readGeometry` (use `QrGeometry.fromIr`),
    `moduleRoles`, `QrRoles`, `ModuleRole`, the `quailAbi*` functions (use
    `Quail.abiVersion` and `Quail.hasReader`), `quailDebugEnvelope` (use
    `Quail.onEnvelopeWarning`), `debugReportEnvelope`, `moduleSize`,
    `perspectiveRatio`, `sideLengths`, the `result*` helpers,
    `selectResults`, `QrHomography`, `validIban`, `validBic` and
    `validBech32`. `CornerSmoother` and `OneEuroFilter` are gone.
  - Renamed: `SilhouettePlacement.center`, `CoreUnavailableException`,
    `QrReadOptions.hidden`, `QrEnvelopeWarning`, and `geometryInBackground`,
    `analyzeInBackground`, `verifyInBackground` and `encodeInBackground`.
  - `ScanTracker`, `QrRandomizer` and `LogoArtwork.fromRgba` take named
    parameters; `QrSelection` has no kind constructor.
- Value equality on style, option and policy types, `QrCode` and
  `QrContent`.
- `Quail.initialize` throws a `StateError` when called again with other
  URLs. SVG and PDF export fill decoration edges like the widget does.
- Linux: the build hook no longer builds a separate static C library, so
  it needs no `llvm-ar`; Flutter's standard Linux setup is enough. Tested
  on arm64 Ubuntu 24.04, and on Windows x64 with Visual Studio 2026.

## 0.1.0-dev.2

- Logos the code wraps (ADR 0031): `QrLogo.artwork`, a `LogoArtwork` of
  where the artwork shows, makes `solveLogo` clear only the modules around
  it instead of the whole shape, so a logo with transparent parts sits in
  the code rather than in an empty box, and may be larger.
- A share logo's padded box ends on module edges, so the light ring around
  it is equally wide on every side. Its width moves by under one module.
- C ABI 0.17: `qr_logo_options` gains `artwork`, `artwork_width` and
  `artwork_height`.

## 0.1.0-dev.1

- First version for pub.dev: a README, an example, topics and screenshots.
  Nothing changes in the API or in what is drawn.
- A logo: a QR finder eye with a quail's plume and beak. The README banner
  is a working code in the shape of a quail, drawn by quail itself.
- The packages depend on each other by version and share one version number.
- The build hook keeps only `hook/build.dart`, as pub.dev asks; its helpers
  moved to `lib/src/build_hook`.

## 0.1.0-dev.0

- Sums up 0.0.16 to 0.0.19: zxing-cpp 3.2.2, a generator 4 to 22 times
  faster where it was slow, a second chance in a fifth of the time, and no
  M0 spike. What quail draws and reads has not changed.
- Compared with other libraries (`benchmarks/libraries-2026-12.md`): encodes
  2.4 to 6 times faster than libqrencode and 7 to 25 times faster than the
  Dart package `qr`.

## 0.0.19-dev.0

- Breaking: `package:quail/spike.dart` and the C function
  `qr_spike_decode_gray8` of the M0 spike are gone (C ABI 0.16). Use
  `decodeFrame` or `QuailReader`, and `qr_read` in C.
- The geometry core is split by job: canvas, module shapes, ribbons,
  patterns and silhouettes. Its output is unchanged.
- `docs/architecture.md` explains how the packages and the core fit
  together; the milestone log moved to `docs/milestones.md`.

## 0.0.18-dev.0

- The second chance (ADR 0018) takes about a fifth of the time: a 720p
  frame without a code costs 16 ms instead of 59 ms on an M3 Max with
  `QrReadPipeline.styled` settings. It reads the same codes.
- Frame quality (`measureQuality`) takes 0.33 ms instead of 0.46 ms.

## 0.0.17-dev.0

- The generator is faster with the same output, byte for byte: encoding 5 to
  15 times, rasterizing 4 to 22 times, the scannability analyzer about 4 to
  15 times, SVG and PDF of curved modules about 2 times and line patterns 1.4
  to 3 times. Numbers in `benchmarks/improvement-2026-12.md`.

## 0.0.16-dev.0

- The reader is built on zxing-cpp 3.2.2 (was 3.1.1), which fixes two
  reported vulnerabilities. The generated corpus decodes exactly as before.
- The build hook compiles zxing-cpp as it is: the stream-free
  `EscapeNonGraphical`, its extra static library and the forced
  compatibility header are gone, because upstream no longer needs them.
- `native_toolchain_c` 0.19.7.
- Builds with `reader: false` are compiled for size and are 12 to 20%
  smaller on Android, measured with the same NDK; the linker folds
  identical functions there.

## 0.0.15-dev.0

- Random looks (ADR 0027): `QrRandomizer(options).look(data, seed:)` and
  the `QrRandomText` extension (`'text'.randomLook(seed: 7)`) pick shapes,
  eyes, outline, decoration, colours (`QrColorScheme`: solid, gradient or
  palette) and a logo size. `QrRandomOptions` and `QrRandomColors` limit
  or pin each part. The same seed gives the same look everywhere. The
  default `QrRandomSafety.scannable` keeps every look inside the safe
  envelope with an ok analyzer verdict; `anything` reports instead.
- Linear gradients in the SVG export (ADR 0028, C ABI 0.13):
  `QrLinearGradient` and `QrExportOptions.gradient` fill every layer
  without its own fill; `QrRandomLook.exportOptions()`
  (`QrRandomLookExport`) maps a look's colours, gradients included. The
  PDF still uses the gradient's first colour. Stops that do not match the
  colours one to one throw an `ArgumentError`.
- Random looks with an outline get 2 modules of outer padding, so nothing
  reaches the edge of the canvas; `QrRandomOptions.outerPadding` (0 to 16)
  sets it, and 0 keeps the canvas of earlier builds.
- The scannable mode re-rolls with `QrRandomizer.retrySeed` instead of
  seed + 1, so neighbouring seeds no longer share a look; a look's `seed`
  still gives it back. Looks that re-rolled differ from earlier builds.
- Patterns (ADR 0029, C ABI 0.14): `QrStyle.pattern` (`QrPattern`) draws
  the code as spiral, concentric, wave, rosette, mandala or op art lines,
  or halftone dots, instead of module shapes: each line is a ribbon whose
  width follows the module under it. `pitch`, `light`, `dark` and
  `patternedFinders` tune it; the defaults are inside the safe envelope.
  Works with every outline, fit and export.
- Random looks draw a pattern half the time; `QrRandomOptions.patterns`
  limits them (`[]` turns them off). The pattern comes from its own
  stream of the seed, so the other parts of a look are unchanged, but a
  look that now draws a pattern can re-roll differently in the scannable
  mode.
- Eye shapes (ADR 0030, C ABI 0.15): `EyeShape.squircle` (frames and
  balls), `flower` and `petals` (balls only) and `dotted` (frames only),
  for finder and alignment patterns; `CornerRadii.leaf(radius)` rounds the
  two corners on the diagonal to the centre. A ball-only frame or a dotted
  ball throws a `QuailException`. `EyeShape` has four more values, so an
  exhaustive `switch` over it needs new cases. Squircle frames and balls
  (|x|^6 + |y|^6) are inside the safe envelope. Flower and petal balls
  stay outside because they read less often than square balls in the
  read-back suite; dotted frames and leaf radii above 1.5 modules stay
  outside because clean codes with thin modules failed to read at 3 pixels
  per module (`benchmarks/eyes-0030.md`). The envelope check and debug
  warnings report them. Random looks pick the new shapes too: the
  scannable mode adds squircle frames and balls, the `anything` mode every
  new shape, so many seeds give other eyes than before in both modes, and
  with a logo a seed can also get another logo size and version.
- Fixed: the reader no longer hangs on an image where the detector finds
  two finder patterns at the same point (seen on arm64 with a blurred
  photo of a patterned code). The vendored zxing-cpp carries a two line
  patch for it.
- Fixed: ring dashes stay inside the outline (their round ends crossed it
  by up to half a stroke), and the polygon outline test no longer
  overflows on canvases wider than about 45 modules.

## 0.0.14-dev.0

- Palette colours (ADR 0025, C ABI 0.12): `QrStyle.paletteSize` (1 to 16)
  and `paletteSeed` give each data and decoration module a palette slot;
  `QrPathLayer.palette` marks layers that carry them.
  `QrExportOptions.palette` colours those modules in SVG and PDF exports.
  The shapes, and so decoding, do not change.

## 0.0.13-dev.0

- Codes inside any figure (ADR 0025, C ABI 0.10): `SilhouettePlacement`
  puts the code at the outline's widest spot instead of its centre, so a
  rabbit, a person or a map works. `QrSilhouette.custom` defaults to it;
  built-in outlines stay centred (`withPlacement` changes either).
  `QrGeometry.symbol` tells where a placed code sits.
- `ModuleShape.barsHorizontal` and `barsVertical` draw runs of dark
  modules as pills; `chain` joins each dot to its dark diagonal
  neighbours and `chainFull` also to row and column ones.
  `QrPathLayer.nonZero` says a layer fills with the non-zero rule.
- The safe envelope takes bars at a scale of 0.5 or more and chains from
  0.6 to 0.8.
- Ring decoration (ADR 0026, C ABI 0.11): `QrStyle.decoration` set to
  `DecorationPattern.rings` fills the outline around the code with
  dashed rings instead of modules, kept one module clear of the code;
  `QrStyle.ringBand` sets how many full rings surround it (default 4).
  Every measured ring code decodes, so rings are in the safe envelope.
- `QrLogo.share` sizes a logo as a share of the code's width (ADR 0015
  amendment); `forSymbol` resolves it to modules and `solveLogo` does so
  for its code.

## 0.0.12-dev.0

- `SilhouetteFit.seamless` (ADR 0024, C ABI 0.9): decoration runs up to
  the symbol in the data's style, so a heart or a circle reads as one
  shape of modules; a light L outside each finder keeps it readable (every
  measured code decodes). Decoration cells crossing the outline are
  clipped to it (path IR layer `LayerRole.decorationEdge`), so every shape
  has a smooth edge.
- The analyzer's quiet zone check measures the light margin around the
  finder patterns.

## 0.0.11-dev.0

- Web backend (ADR 0023): `package:quail` compiles for the web and runs
  the same core as WebAssembly. Call `Quail.initialize` once on the web
  (`QuailBackend` tells which backend runs); on native targets it
  completes at once.
- `QuailReader` decodes in a Web Worker on the web and reports where it
  decodes through `backend` (`QrReaderBackend`).
- Without the module, encoding uses the pure-Dart encoder, plain square
  styles draw in Dart and everything else throws `CoreUnavailable`.
- Internal: every native call goes through one core layer with struct
  layouts shared by `dart:ffi` and WASM; the `*InIsolate` helpers run
  inline on the web.

## 0.0.10-dev.0

- Scannability analyzer (R6, ADR 0022, C ABI 0.8): `QrAnalyzer` returns a
  `QrScannabilityReport` with a score, a verdict and `QrScanReason`s for
  codewords, finders, timing, alignment, format, quiet zone, ink, contrast
  and module size, plus `QrScanFlag`s.
- Safe envelope: `QrSafeEnvelope.check` lists `QrEnvelopeViolation`s.
  Debug builds report styles outside it once through `quailDebugEnvelope`.
- Round-trip verifier: `QrVerifier` renders geometry and reads it back.

## 0.0.9-dev.0

- Code silhouettes (ADR 0021, C ABI 0.7). Breaking: the `Silhouette` enum
  is replaced by `QrSilhouette`: `square`, `circle`, `roundedSquare`,
  `squircle`, `polygon(sides)`, `custom(points)` and the presets `heart`,
  `star`, `shield` and `speechBubble`. `Silhouette.circle` becomes
  `QrSilhouette.circle`.
- `QrStyle.silhouetteFit` (`symbol` by default: the outline keeps one
  module of quiet zone and sits closer to the code; `quietZone` for the
  previous margin) and `QrStyle.outerPadding`.
- `QrGeometry.outline` and `LayerRole.outline`; SVG and PDF backgrounds
  follow the outline (`QrExportOptions.backgroundShape`).
- Smaller native library (ADR 0011 review): on Android arm64 about 35%
  smaller. The Chinese and Korean multi-byte character sets (ECIs 28 to
  32) are opt-in with `hooks: user_defines: quail: cjk_charsets: true`;
  without it, codes in those sets read with raw bytes and no text.
  Shift_JIS (QR Kanji mode) and all other character sets stay.
- Decoration modules lie wholly inside the outline. The circle silhouette
  now has a tighter margin and a circular background, so its output
  differs from 0.0.8.

## 0.0.8-dev.0

- M8 (ADR 0019): `FrameSource` and the capability interfaces
  `TorchControl`, `ZoomControl`, `FocusControl`, `LensControl` and
  `FreezeControl`; `QrLens`, `QrLensFacing` and `QrLensType`.
- `FrameView.withCrop`.

## 0.0.7-dev.0

- M7 reader intelligence (ADR 0018). C ABI 0.6: `second_chance` and a
  hidden-module style hint in `qr_read_options`, result flag 16 for the
  second chance, and `qr_measure` for frame quality.
- Second chance for styled codes: shape-agnostic finder detection (a ring
  enclosing a ball, any eye shape), grid estimation with the alignment
  pattern, module-centre sampling, and an in-house decoder (format and
  version information, unmasking, de-interleaving, Reed-Solomon with
  erasures, segment parsing). On the generated corpus decode rate goes
  from 89.4% to 97.9% with no wrong payloads.
- `QrFrameQuality`, `measureFrame`, `QrHintPolicy`, `ScanHint` and
  `ScanHintAdvisor` (debounced hints and a zoom suggestion); the
  `balanced` pipeline measures quality.
- Geometry: `QrViewport` (image to view through rotation, mirror, fit and
  pixel ratio, and back), `QrHomography`, `OneEuroFilter` and
  `CornerSmoother`; `moduleSize`, `perspectiveRatio`, `sideLengths`.
- `QrReadOptions.secondChance` (on by default, off in `fast`) and
  `hiddenModules`; `QrSymbolInfo.secondChance`.
- `package:quail/reader.dart` exports the reader alone.
- `QrReadPipeline.balanced` now runs every zxing-cpp pass whenever its
  cheap pass reads nothing (it used to escalate only on a detected
  symbol, so it never read inverted codes), without the second chance.
  New `QrReadPipeline.styled` adds the second chance for live scanning of
  styled codes.

## 0.0.6-dev.0

- M6 reader core. C ABI 0.5 adds `qr_read` (frames in gray8, RGBA or BGRA
  with stride, crop and rotation; every zxing-cpp reader option) and
  `QR_ERR_FORMAT_NOT_COMPILED`.
- `QuailReader` decodes on a worker isolate with one copy per frame and
  latest-frame-wins scanning (ADR 0008); `decodeFrame` reads on the
  calling isolate; `decodeImage` takes an injected codec.
- `QrReadResult` with text (UTF-8 by default, ECI aware, invalid text
  reported), raw and ECI bytes, version, level, mask, unused error
  correction, orientation, mirrored and inverted flags, structured-append
  info and corners in source pixels.
- `QrReadPipeline` presets (`fast`, `balanced`, `thorough`, `stillImage`)
  with adaptive escalation inside a time budget.
- Multi-code selection (`QrSelection`) and cross-frame tracking
  (`ScanTracker`, `scanEvents`): confirmation, dedupe, cooldown, once mode
  and lifecycle events.
- Typed content (`QrContent`) with parsers and builders for URLs, Wi-Fi,
  vCard, MeCard, calendar events, geo, tel, SMS, email, EPC payments,
  otpauth, crypto payment URIs and deep links, and an offline advisory
  `ContentGuard` (ADR 0012).
- Linux and Android builds link libm, which the reader needs.

## 0.0.5-dev.0

- M4: logo solver (ADR 0015) with per-block budget, function pattern checks,
  kept alignment patterns and largest safe size; C ABI 0.4 adds
  `qr_logo_solve` and a `hidden` mask in `qr_geometry_options`.
- Dart: `QrLogo`, `solveLogo`, `QrLogoSolution`, `LogoShape`, `LogoVerdict`;
  `QrRenderer.geometry` takes the excavation mask.

## 0.0.4-dev.0

- M3: C ABI 0.3 with `qr_buffer` results, `qr_status_message`,
  `qr_geometry_build`, `qr_export_svg`, `qr_export_pdf`, `qr_rasterize` and
  `qr_roles`; the build hook compiles the whole core.
- Public Dart API: `QrEncoder`, `QrRenderer`, `QrGeometry`, `QrStyle` and
  style types, `QrExportOptions`, `QrRaster`, `QrRoles`, `QuailException`,
  with isolate variants and an ABI version check.
- `QrSymbol` is now the public value `QrCode`.

## 0.0.3-dev.0

- M2: module roles with codeword and bit per data module; fixed-point
  geometry (ADR 0006) with per-module, connected and liquid shapes, eye and
  alignment styles, circle silhouette; path IR serializer and validating
  parser; deterministic rasterizer (ADR 0007); SVG and PDF exporters.
- Full-size square modules are traced as merged outlines (no seams).

## 0.0.2-dev.0

- M1 encoder: ISO/IEC 18004 Model 2 versions 1-40, levels L/M/Q/H,
  numeric, alphanumeric, byte, Kanji (from Shift JIS) and ECI segments,
  optimal segmentation, automatic and forced masks, typed errors
  (invalid argument, invalid UTF-8, empty payload, capacity exceeded with
  required and available bits).
- Pure-Dart reference encoder with byte-identical output to the C++ core.
- C ABI 0.2: `qr_encode` with versioned option and info structs.
- zxing-cpp builds force-include `quail/compat.h` (missing `<cstdlib>` in
  `librscpp/poly.h` with LLVM 23 libc++).

## 0.0.1-dev.0

- M0 spike: build hook compiles the C++ core and the vendored zxing-cpp
  QR reader; `qr_abi_version` and a grayscale decode spike over FFI.
