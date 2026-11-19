# ADR 0004: Web strategy

Status: Accepted (2026-11-19)

## Context

The owner made web a v1 target for the generator and the reader and asked
that the release ship everything web needs. `dart:ffi` is not available on
the web. `code_assets` 2.2.0 defines the target operating systems Android,
Fuchsia, iOS, Linux, macOS and Windows only, so build hooks cannot produce a
WASM module today.

A strict Content Security Policy without `'wasm-unsafe-eval'` blocks
WebAssembly compilation, so some sites cannot run WASM at all.

## Decision

- Build the same C++ core and zxing-cpp to WASM with Emscripten 6.0.13 in CI,
  outside the build hooks. Ship the `.wasm` and its JS loader as package assets
  of `quail_web`, with the URL configurable at initialisation and no reliance
  on `TextEncoder` or a fixed fetch path.
- Load it through `dart:js_interop` only.
- Ship the pure-Dart reference encoder in the release as the generator's
  fallback when WASM cannot load. It is the same code used as the
  differential-test oracle, and CI proves its matrices match the C++ encoder
  byte for byte. The pure-Dart encoder covers encoding only (matrix and
  module roles); path geometry and export fall back to Dart ports only if the
  M10 measurements show they are needed.
- The reader has no pure-Dart fallback. Without WASM it reports
  `ReaderUnavailable` with the reason.
- Emscripten 7.0.0 (released 2026-11-06) is evaluated in a separate branch
  before the pin moves.

## Consequences

- Two encoders exist, so determinism depends on the differential tests that
  compare them over random and boundary payloads in CI.
- The web package grows by the size of the WASM module; ADR 0011 budgets it.
