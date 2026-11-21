# ADR 0027: Random looks, Dart extensions and a browser extension

Status: Accepted (2026-11-21)

## Context

The owner wants a way to generate random QR codes that stay fully
customizable, offered as Dart extension methods and as a browser
extension too (2026-11-21). Answers so far:

- Extension: both Dart extension methods and a browser extension.
- Safety: both a scannable mode and an anything-goes mode.
- The randomizer may pick shapes and eyes, colours, outline and
  decoration, and the logo's placement; the caller can pin or limit each.

What a look is made of today (read from the source on 2026-11-21):

- `QrStyle` (package `quail`): module shape (square, rounded, circle,
  diamond, connected, liquid, bars horizontal and vertical, chain, chain
  full), scale and radius; finder and alignment eyes (square, rounded,
  circle, diamond, as data) with corner radii; outline (square, circle,
  rounded square, squircle, polygon, heart, star, shield, speech bubble,
  custom) with fit (symbol, quiet zone, seamless) and placement;
  decoration (modules or rings) and ring band; palette size and seed.
- Colours live in `quail_flutter` brushes (solid, linear, radial and
  sweep gradients, palette, image, shader) and `QrBackground`; exports
  take solid fills and a palette (`QrExportOptions`).
- Logos: `QrLogo.share` with rect, rounded rect or circle shapes.
- `QrSafeEnvelope` and `QrAnalyzer` say whether a style is scannable;
  `QrVerifier` reads a code back.
- Flutter 3.50 on this machine builds web apps with `--csp` (no dynamic
  code) and `--no-web-resources-cdn` (CanvasKit bundled locally), which a
  Manifest V3 extension needs; this is not yet tried with quail.

## Decision

### The randomizer (package `quail`)

- `QrRandomizer(QrRandomOptions options).look(int seed)` returns a
  `QrRandomLook`: a `QrStyle`, a `QrColorScheme` (background, a fill mode
  of solid, linear gradient with an angle, or palette, with its colours,
  and eye colours, all as `QrColor`) and an optional `QrLogo` spec. Plain
  data, no Flutter types, so it works in exports and on the web.
- The same seed and options give the same look on every platform: a
  small integer generator (a golden-ratio counter through the murmur3
  finalizer, 32-bit, products split into 16-bit halves) defined in the
  package, never `dart:math` `Random`, whose sequence is not specified.
- `QrRandomOptions` lists, for each part, the allowed choices or ranges:
  module shapes, scale and radius ranges, eye shapes, outlines, fits,
  decorations, ring band range, colour modes, a hue range or a fixed list
  of colours, background light or dark, logo shapes and share range. A
  one-element list pins that part. Defaults allow everything the safety
  mode allows.
- `QrRandomSafety.scannable` (default) draws only from choices inside the
  safe envelope, builds colours with a contrast of at least 4.5 between
  every fill colour and the background, then checks the result with
  `QrSafeEnvelope` and `QrAnalyzer` on the caller's encoded code and
  re-rolls (next seed in a fixed sequence, at most 16 tries) until the
  verdict is ok. `QrRandomSafety.anything` draws from every option the
  library has and returns the analyzer's verdict with the look, so the
  caller decides.

### Dart extensions

- `package:quail`: `extension QrRandomText on String` with
  `randomLook({int seed, QrRandomOptions options})`, encoding the string
  and returning the look and its verdict.
- `package:quail_flutter`: `extension QrRandomLookBrushes on QrRandomLook`
  (`brushes`, `background`) and `extension QuailRandomText on String` with
  `toRandomQuailCode({int seed, QrRandomOptions options, ImageProvider?
  logo})`, returning a ready `QuailCode`.

### Gallery

- A Random tab: re-roll, seed field, safety switch and a pin control per
  part, the code with its analyzer badge and the Dart call that makes it.

### Browser extension (`quail_extension`)

- A Chrome Manifest V3 extension: the toolbar popup shows a random look
  for the current page's URL (permission `activeTab` only), with re-roll,
  the seed, the safety switch, pins per part, and download as SVG or PNG
  and copy as PNG.
- Built as a Flutter web app with `--csp --no-web-resources-cdn`, reusing
  `quail_flutter` and the randomizer; the core loads from the package's
  WASM assets. The extension's CSP allows `'wasm-unsafe-eval'` only; no
  remote code. Nothing leaves the browser.
- A spike comes first: if the popup cannot load within the CSP or opens
  too slowly, the extension is written as a small plain page over the
  same WASM core and its SVG export instead, and this ADR records why.
- Publishing to the Chrome Web Store is the owner's step, not part of this
  work.

## Verification

- The same seed gives byte-identical `QrRandomLook` values and path IR on
  the VM, dart2js and dart2wasm (test).
- Scannable mode: 1000 seeds over a corpus of payloads each give a look
  inside the envelope whose code reads back through `QrVerifier`, with 0
  wrong payloads; the number of re-rolls is recorded in a benchmark.
- Pins: a pinned part never changes across seeds (property test).
- Flutter: random looks paint and decode in widget tests.
- Extension: loads under its CSP in Chrome, reads the tab URL, exports an
  SVG that decodes; checked by hand in the in-app browser, with the steps
  in its README.

## Consequences

- Users get scannable random looks in one call, in Dart and in the
  browser, reproducible by seed.
- A third package to keep building; it depends on Flutter web staying
  compatible with Manifest V3.
- Gradients are not in the SVG and PDF exports yet, so the extension's
  SVG download draws a linear-gradient look in its first colour; PNG
  downloads show the real gradient.

## Owner decisions (2026-11-21)

- Approved.
- Default safety: scannable; anything is the opt-in.
- Browsers: Chrome and Firefox. One Manifest V3 extension serves both:
  Firefox reads `browser_specific_settings.gecko` and Chrome ignores it.
  Loading in Firefox is part of the spike.
- Delivery: one PR.

## Implementation notes (2026-11-21)

- Generator: a plain xorshift32 turned out to be linear in the seed bits,
  so consecutive seeds made the same choices (eight seeds in a row all
  drew square finder frames). It was replaced before release by a
  golden-ratio counter through the murmur3 finalizer (`Mix32`); the VM
  and Chrome give the same first values (test).
- Contrast is decided with integers: a table of the 256 sRGB channel
  values in linear light (millionths) and WCAG luminance weights, so the
  choice to darken a colour never depends on a platform's `pow`.
  Colours come from HSL with exactly rounded arithmetic only.
- Diamond is not a valid finder or alignment frame in the core, so frame
  choices never include it, even in the anything mode.
- A look with a logo is encoded at level H at the smallest version where
  the logo fits at its share, the same search `QuailCode` makes, and
  carries those encode options.
- Measured in `benchmarks/random-0027.md`: scannable mode, 1000 of 1000
  looks inside the envelope with an ok verdict, all read back, 0 wrong
  payloads, at most 7 re-rolls; anything mode, 805 of 1000 read back,
  0 wrong payloads.
- Extension: Flutter web with `--csp --no-web-resources-cdn`, CanvasKit
  pinned to the full variant in a custom `flutter_bootstrap.js` with no
  service worker, Roboto and Material Icons bundled; the build script
  removes the other renderer builds and debug symbols (41 MB to 11 MB).
  Served with the extension's CSP (`tool/preview.py`), the popup loads,
  encodes the given address and re-rolls with no console errors and no
  request leaving the extension's own files.
- Not verified here: loading the unpacked extension in Chrome (it needs
  Developer mode, a step for the owner) and in Firefox (not installed on
  the build machine).

