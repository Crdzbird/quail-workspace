# Changelog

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
