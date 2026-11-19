# ADR 0016: Animation and render caching

Status: Accepted (2026-11-19)

## Context

R8 asks for GPU-driven animation of colors, gradients, shapes, module-level
transitions (fade, scale, ripple, wave, typewriter) and payload-to-payload
morphs with stable module identity, without regenerating geometry per frame,
and with a guarantee that the code settles on a scannable frame. R9 asks for
cached paths, picture caching for static layers, repaint rules that react
only to the animation value (the pretty_qr#74 class of bug), and correct
handling of the device pixel ratio (the qrcode.react#372 class of bug).
Section 8 asks that path build stays under one frame, which M4 showed is not
true for large codes built synchronously (6.5 to 9 ms for version 38 on
desktop).

Checked on 2026-11-19 with Flutter 3.50.0: `FlutterFragCoord()` returns the
draw call's local coordinates (before the canvas transform) under both the
Skia and the Impeller test backends (`flutter test` and
`flutter test --enable-impeller`, probe shader drawn under a translate and a
scale). `FragmentShader.setImageSampler` samples with `FilterQuality.none`
by default, and `decodeImageFromPixelsSync` creates an image from RGBA bytes
without waiting, but only on Impeller (it throws "not implemented on
Skia"), so field images are recorded as pictures and rasterised with
`toImageSync` instead. Device checks (`quail_gallery/integration_test/
motion_render_test.dart`) decode mid-animation frames on a Pixel 7 Pro
(Impeller and Skia flags), on macOS (both) and on the iOS simulator, which
confirms the coordinate space there. VERIFY on web when styled codes reach
it (M10).

## Decision

### Module field shader

- One fragment shader, `shaders/quail_modules.frag`, draws a "module field":
  for each pixel it finds the module cell, reads that module's state from a
  small image (one pixel per module, built once per transition),
  computes the module's own progress and returns a coverage value.
- Per-module progress is `p = clamp((t - d * (1 - spread)) / spread, 0, 1)`,
  eased in the shader, where `t` is the global progress and `d` in 0 to 1 is
  the module's delay from its order: together (fade, scale), reading order
  (typewriter), distance from a focus point (ripple), position along a
  direction (wave) or a hash of the cell (random). `floor` sets the value at
  `p = 0`, so a repeating animation can keep modules at, for example, 80%
  scale and stay scannable.
- The look maps `p` to alpha, scale or both.
- Two drawing modes share the shader:
  - Shape mode, for per-module shapes (square, rounded, circle, diamond):
    the shader evaluates a signed distance function of the module shape and
    anti-aliases it with the size of a device pixel passed as a uniform.
    Shape morphs interpolate two distance functions.
  - Mask mode, for merged shapes (connected, liquid): the cached path is
    drawn as usual and the field masks it (`BlendMode.dstIn`) cell by cell.
- The texture holds three states per module: absent, animated, pinned
  (always fully drawn). In a payload morph between codes of the same
  version, modules dark in both codes are pinned in the new code and absent
  in the old one, so they never move: that is the stable module identity.
  Codes of different versions cross-fade the whole data layer.

### Colors, gradients and other layers

- Any two brushes cross-fade exactly inside one layer: the layer is filled
  with the old brush, then the new brush is drawn with alpha `t` and
  `BlendMode.srcATop`. Shaders and paints are built once per transition;
  only alphas change per frame.
- Finder, alignment, timing and decoration layers are cached paths. When
  the old and new paths differ they cross-fade in one layer with
  `BlendMode.plus`, which keeps the sum of coverages exact; when they are
  equal they are drawn once.

### Settling and scannability

- When the animation reaches its end the painter draws the cached static
  scene, exactly as `QuailCode` does without motion, so the settled frame
  is the static frame by construction.
- `pauseOnTouch` and a `hold` listenable force the settled frame while
  held. Reduced motion (`MediaQuery.disableAnimations`) skips transitions.
- `scannableWhenSettled(effect)` checks the effect's model (mirrored in
  Dart) settles every module at full size and alpha; tests also decode
  captured settled frames, and frames of a repeating animation with
  `floor` 0.8, with the product reader.

### Repaint rules and caching (R9)

- The background is painted by its own `CustomPaint` inside its own
  `RepaintBoundary`, so the engine keeps its picture layer while the code
  animates. The code painter takes the animation as its `repaint`
  listenable, so ticks repaint only that layer and never rebuild widgets.
- quail creates no `Path`, `Picture`, `Shader` or `Image` per frame. Tests
  count builds and paints over many frames; the timeline run is recorded
  in `benchmarks/`.
- Anti-aliasing width uses the canvas transform and the device pixel ratio
  read from `MediaQuery`, so a ratio change (browser zoom) repaints at the
  new resolution.

### Background scene builds

- Encoding, the logo solver and geometry run in a background isolate when
  the payload is larger than a threshold chosen from measurements (recorded
  in `benchmarks/`); `ui.Path` objects are then created on the UI isolate.
  The previous scene stays on screen until the new one is ready.

## Consequences

- Animation frames cost one or two shader draws and a few layers, with no
  geometry work and no native calls.
- Shape mode renders module shapes with distance functions, not with the
  core's paths, during the animation only; the difference is below a pixel
  and disappears when the painter switches to the static scene.
- Brush changes on the background snap instead of animating.
- Interrupting a transition starts the next one from the target of the
  current one, which can jump.
- Floating-point shader output is not deterministic across GPUs. This does
  not affect R2, which covers matrices, paths and exports, not animation
  frames.
