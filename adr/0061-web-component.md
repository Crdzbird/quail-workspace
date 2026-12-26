# ADR 0061: Web component

Status: Accepted (2026-12-26)

## Context

Feature 28 of the roadmap to 1.0: quail's styled codes reach the web only
through Flutter. Most web pages are not Flutter apps, but the core already
runs in the browser as WebAssembly (ADR 0023).

## Decision

- `quail_element`, an npm package (`quail-qr-element`, not yet
  published) of plain ES modules: `loadQuail()` loads the Emscripten
  module once and returns a `QuailCore` whose `svg(text, options)` calls
  the C ABI directly: `qr_encode`, `qr_geometry_build` and
  `qr_export_svg`, with structs written into the module's heap.
- Struct offsets and shape names are not written by hand: `quail/tool/
  element_layouts.dart` generates `src/layouts.js` from the same
  declarative `CStruct` descriptions the Dart bindings use, for wasm32.
  The test script fails when the file is out of date.
- `<quail-code>` renders into its shadow root on connection and on every
  attribute change (`data`, `ecc`, `shape`, `scale`, `eye`, `color`,
  `background`, `size`, `label`); the SVG carries `role="img"` and the
  label (the data by default) as its accessible name. It fires
  `quail-render` or `quail-error`.
- 64 bit C values cross as BigInt (`qr_export_svg`'s length,
  `qr_buffer_size`), as the module is built with WASM_BIGINT.

## Verification

`tool/test_element.sh`, run by the pipeline's web stage, serves a test page
to headless Chrome that renders an element (circles at 0.9, squircle eyes,
a custom colour) and calls the API (rounded modules, level H); both SVGs,
rendered by Chrome, read back with quail.

## Consequences

- The element offers the core's shapes and colours, not quail_flutter's
  brushes, logos or motion.
- Publishing to npm is a separate decision.
