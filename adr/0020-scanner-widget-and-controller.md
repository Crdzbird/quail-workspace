# ADR 0020: Scanner widget, controller and lifecycle

Status: Accepted (2026-11-20)

## Context

R21 asks for `QuailScanner` built from replaceable layers (preview, scan
window, overlays, feedback, state builders, controls), a
`ScannerController` with a headless mode, lifecycle handling, theming from
the generator's shape system and accessibility. R23 (native) asks for a
fallback where no camera exists. The reader already provides
`QuailReader` (worker isolate, latest frame wins), the pipelines `fast`,
`balanced`, `styled` and `stillImage`, `ScanTracker` with `QrScanPolicy`
(confirmation, cooldown, lifecycle events), `QrSelection`
(`first`, `all`, `nearestToCenter`, `largest`, `insideWindow`),
`ScanHintAdvisor` and `QrViewport` (ADR 0008, 0018). Frame sources are
ADR 0019.

## Decision

### Controller (headless)

- `ScannerController` owns one `FrameSource`, one `QuailReader` and one
  `ScanTracker`; it works without any widget.
- State is a `ValueListenable` of a sealed `ScannerState`: `idle`,
  `starting`, `running`, `paused`, `failed(ScannerFailure)`.
- Outputs: `Stream<ScanEvent>` (`CodeAppeared`, `CodeUpdated`,
  `CodeLost`, `FrameScanned`), `Stream<ScanHint>` and the latest
  `QrScanFrame` for overlays.
- Commands: `start`, `stop`, `pause`, `resume`, `setPipeline`,
  `setPolicy`, `setWindow`, `freeze` and `unfreeze`, and the source's
  capabilities when present (`torch`, `zoom`, `focusAt`, `selectLens`).
- Default pipeline `balanced`; apps scanning their own styled codes pass
  `styled` and the generator's hidden modules (ADR 0018).

### Scan window and decoding region

- `ScanWindow` is a shape (rect, rounded rect, circle, any `Path`) plus a
  placement (`fixed`, `centered`, `draggable`, `followCode`).
- Decoding is restricted to the window: its widget-space bounds go through
  the inverse `QrViewport` to an axis-aligned crop in frame pixels, sent
  as `FrameView.crop`, so the native reader never sees pixels outside it.
  For non-rectangular shapes, results whose centre falls outside the shape
  are dropped (`QrSelection.insideWindow`).
- `followCode` moves the window to the tracked code's mapped bounds with
  the corner smoother (ADR 0018); `draggable` uses a pan gesture with
  48 dp handles.

### Layers and overlays

- `QuailScanner` stacks: preview (from the `PreviewSource`, with fit
  `cover` by default, rotation and mirroring from the source), overlay
  painters, controls, and state builders. Every layer is a parameter with
  a default.
- Overlays are `CustomPainter`s that read the window, the mapped code
  corners and an animation value: `DimOutside`, `CornerBrackets`,
  `ScanLine`, `Pulse`, `CodeOutline` (polygon from mapped corners) and
  `SuccessMorph` (window morphs to the code outline on confirmation).
  They compose in a list; apps add their own.
- Theming: the window and bracket shapes accept any `Path`, and a helper
  builds one from the generator's eye shapes so a scanner can match the
  codes an app draws.
- Animation runs on one `AnimationController` per scanner; with
  `MediaQuery.disableAnimations` overlays draw their static state.

### Feedback, controls and states

- `onDetect` callback and the event stream; optional built-in haptics
  (`HapticFeedback`), a sound hook (a callback; no audio dependency) and
  freeze on result (`pausePreview`).
- Controls (torch, zoom slider and pinch, tap to focus, lens and camera
  switch, pick from gallery) appear only when the source offers the
  capability. Pick from gallery is a callback the app implements (for
  example with `image_picker`); quail decodes the returned bytes with
  `decodeImage` and a Flutter image codec, so `quail_flutter` takes no
  picker dependency.
- Builders for `starting`, `permissionDenied`, `restricted`, `noCamera`
  and `failed` with plain defaults. `noCamera` offers the gallery callback
  as the fallback R23 asks for.

### Lifecycle

- On `AppLifecycleState.inactive` and `paused` the controller stops the
  stream and releases the camera; on `resumed` it starts again and
  re-checks permission, so a permission granted in Settings takes effect.
- Orientation changes update the frame rotation and the viewport on the
  next frame; nothing restarts.
- `dispose` closes the reader after draining pending frames.

### Accessibility

- Results are announced through a Semantics live region; controls are at
  least 48 by 48 dp with labels; haptics are offered as an alternative to
  sound; reduced motion as above.

### Testing and acceptance

- A `FakeFrameSource` (in `quail_flutter`, test-only export) replays
  rendered or recorded frames, so widget and golden tests cover every
  layer, state builder and the window crop without a camera.
- Integration test on the Pixel 7 Pro: time from code entering the frame
  to the first `CodeAppeared`, decode time per frame, and UI frame times
  while scanning (no build or raster frame over 16 ms caused by the
  scanner).
- The gallery gets a Scanner tab with every layer swapped for an
  alternative.
- `quail_flutter/doc/device-matrix.md` records the devices actually run.

## Consequences

- One scanner widget serves the camera, files and tests; apps that want
  their own UI use the controller alone.
- No audio, picker or permission-handler dependency in quail packages;
  apps wire those through callbacks.
- iOS results depend on the owner's device availability (open question
  in the M8 plan); the simulator has no camera.
