# ADR 0023: Web backend for the generator and the reader

Status: Accepted (2026-11-20)

## Context

M10 asks for the web backend (WASM) for the generator and the reader,
including Worker decoding. Acceptance: the same goldens pass on web, and the
web criteria of R22 and R23 are met. ADR 0004 fixed the strategy: the same
C++ core built with Emscripten outside the build hooks, loaded through
`dart:js_interop`, shipped as assets of `quail_web` with a configurable URL,
the pure-Dart reference encoder as the fallback when WASM cannot load, and no
reader fallback.

Today (read from the source on 2026-11-20):

- `quail` imports `dart:ffi` in 36 files under `lib/src`: the `@Native`
  bindings, the `Struct` mirrors of the C structs and the code that fills
  them (`style_struct.dart`, `logo_solver.dart`, `export_calls.dart`,
  `read_pass.dart`, `frame_struct_fill.dart` and others). A web app that
  imports `package:quail/quail.dart` does not compile.
- `tool/build_wasm.sh` builds only the M0 spike: zxing-cpp plus
  `quail_abi.cpp`, exporting `qr_abi_version`, `qr_has_reader` and
  `qr_spike_decode_gray8`. Its size was 312,749 bytes after the ADR 0011
  review. CI builds it with Emscripten 6.0.13 and checks that the glue has
  no `TextEncoder`, `eval(` or `new Function`.
- `quail_web` loads that module (`QuailWasm`, `loadQuailModule`) and the
  gallery shows "arrives with the WASM backend (M10)" on every showcase
  page on the web.
- `QuailReader` decodes on a worker isolate (ADR 0008); the web has no
  isolates, and ADR 0008 deferred the web to a Worker in M10.
  `scene_builder.dart` and other `*InIsolate` helpers call `Isolate.run`,
  which the web does not support.
- `camera_web` delivers RGBA frames (ADR 0009); `QrPixelFormat` already has
  `rgba8888` and `bgra8888`.

## Decision

### One API, two ways to call the core

- Every call into the core goes through one internal interface in `quail`
  (`CoreCalls`: encode, geometry, roles, logo, SVG, PDF, rasterize, analyze,
  envelope, read, measure). `ffi_calls.dart` implements it with `@Native`
  bindings; `wasm_calls.dart` implements it on the Emscripten module. A
  conditional import (`dart.library.js_interop`) picks one, so
  `package:quail/quail.dart` compiles on every platform and the public API
  does not change.
- Struct marshalling is shared. The `dart:ffi` `Struct` mirrors are replaced
  by layout tables in plain Dart (field offsets computed for 8-byte pointers
  on native and 4-byte pointers on wasm32) that write into a byte view of
  memory from either backend. Native tests then exercise the same
  marshalling code that runs on the web. A test compares every table with
  `sizeof` and `offsetof` from the C header, built natively and with
  Emscripten in CI.
- The C ABI does not change: the same `qr_*` functions are exported from
  the WASM build, listed from `quail.h` by the build script, plus `malloc`
  and `free`.

### Loading

- `Quail.initialize({Uri? scriptUrl, Uri? wasmUrl})` loads the module on the
  web and completes at once on native. Calls before it completes throw a
  `StateError` naming `Quail.initialize`. After it, every call is
  synchronous, as on native.
- The JS loader moves from `quail_web` into `quail` (pure Dart,
  `dart:js_interop` and `package:web`). `quail_web` keeps the assets
  (`quail.js`, `quail.wasm`, the worker script) and adds
  `QuailWeb.ensureInitialized()`, which passes the Flutter asset URLs, so
  a Flutter app needs one line. Apps that are not Flutter pass their own
  URLs.
- When the module cannot load (for example a CSP without
  `'wasm-unsafe-eval'`), `Quail.initialize` completes with
  `QuailBackend.dartFallback`: the encoder runs the pure-Dart reference
  encoder (ADR 0004), and what needs the core reports
  `CoreUnavailable` with the reason. What the generator paints in that
  case is the open question below.

### Off the UI thread

- `QuailReader` on the web runs one dedicated Worker with its own module
  instance. The worker script is a static asset (no blob URL, no `eval`,
  no inline script) whose URL is configurable. Frames are posted with their
  `ArrayBuffer` transferred; the worker calls `qr_read` and posts back the
  same result buffer the native worker returns, parsed by the same Dart
  code. Latest frame wins and the single pending slot of ADR 0008 apply
  unchanged.
- Without Worker support the reader decodes on the main thread, throttled
  to one frame per 100 ms, and `QuailReader.backend` reports it.
- Every `*InIsolate` helper (`geometryInIsolate`, `analyzeInIsolate`,
  `verifyInIsolate`, the scene builder) runs inline on the web. The cost is
  measured; a geometry Worker is added only if a version 40 styled build
  costs more than one frame (16 ms) on the reference laptop.

### Camera and scanner

- `CameraFrameSource` on the web takes `camera_web`'s RGBA frames and the
  worker converts them to gray8. The scan window restricts decoding on the
  web as elsewhere (R21). The `getUserMedia` secure-context, permission
  and iOS Safari or PWA resume cases are covered by browser integration
  tests on Chrome and, where CI allows, Safari.

### Determinism and verification

- `quail`'s golden and differential tests run with `dart test -p chrome`
  under both compilers (dart2js and dart2wasm) against the WASM build: the
  encoder goldens, `test/goldens/geometry.txt` and the SVG and PDF bytes
  must match native byte for byte.
- The analyzer, envelope and verifier tests of ADR 0022 run on the web as
  well.
- `quail_flutter` gets web smoke tests (render, read back with
  `verifyScene`). Pixel goldens stay native-only, because CanvasKit and
  skwasm rasterize differently; that is recorded, not hidden.
- The gallery's showcase pages work on the web; the web build in CI loads
  them in headless Chrome and fails on any console error.

### Size

- The WASM module (core, analyzer and QR reader, `-Os`) and its gzip size
  are measured at the first full build and recorded in ADR 0011 with a
  budget of that measurement plus 10 percent, checked in CI like the
  Android libraries.

## Consequences

- A refactor of every native call site in `quail` before any web feature
  appears; the native tests guard it, and binary sizes and speed are
  compared before and after.
- Web users call `Quail.initialize` (or `QuailWeb.ensureInitialized`)
  once; native users may call it and lose nothing.
- Two module instances run on a page that both paints and scans (main
  thread and reader Worker), doubling the WASM memory.
- Emscripten stays on 6.0.13; 7.0.0 is evaluated in a separate branch as
  ADR 0004 says.

## Measured refinements (2026-11-20)

- The C ABI is unchanged (still 0.8). Emscripten 6.0.13 always passes
  `int64_t` as a JS `BigInt` (`WASM_BIGINT` is deprecated there), so the
  web bindings convert the `ir_length` parameters and the
  `qr_buffer_size` result with `BigInt` and `Number`.
- The layout tables live in `quail/lib/src/core/structs_*.dart`.
  `layout_dump` (native and Emscripten) writes the compiler's sizes and
  offsets to `quail/test/fixtures/layout/c_layout_64.json` and
  `c_layout_wasm32.json`; the Dart test compares every table with both,
  and CI regenerates both and diffs them on Linux, macOS, Windows and
  Emscripten.
- The loader moved into `quail` (which now depends on `package:web`).
  `Quail.initialize` also takes `workerUrl`, and `QuailWeb` passes the
  asset URLs through `ui_web.assetManager.getAssetUrl`.
- A Worker request is a wasm32 memory image of the structs and pixels,
  laid out by the same tables, plus the offsets of its pointer fields.
  `quail_web/assets/quail_reader_worker.js` copies the image into its
  heap, adds its base address to those fields, calls `qr_read` or
  `qr_measure` and posts back the result buffer. The pipeline's
  escalation rules (`PipelineRun`) run on the page for both the native
  and the web reader; each pass is one message. `QuailReader.backend`
  says where frames are decoded (`QrReaderBackend`).
- No geometry Worker: a version 38 styled build takes 2.3 to 2.5 ms in
  Chrome, well under one frame, so the `*InIsolate` helpers run inline on
  the web.
- Without the module, `QrRenderer.geometry` draws plain square modules in
  Dart for a style that has nothing else (`plainGeometry`); any other
  style, a logo or an export throws `CoreUnavailable`. `quail_flutter`
  falls back to plain squares without the logo and says so once in debug
  builds.
- The same test files run on the VM and in Chrome under dart2js and
  dart2wasm: a `useCore` helper loads the module, golden files are read
  over HTTP in a browser, and the FNV-1a hash of the goldens is computed
  on 16-bit limbs. Four suites stay VM-only: the build hook, the FFI
  binding list, the layout file check and the M0 spike.
- The gallery is not loaded in headless Chrome in CI: Chrome's new
  headless mode does not wait for the app to start, so the check was
  flaky. CI builds it with dart2js and with dart2wasm, and it is checked
  by hand in a browser before each release, like Safari.
- Not yet done: `flutter test --platform chrome` smoke tests for
  `quail_flutter` (its web path is checked by hand through the gallery's
  Verify action on both builds) and camera scanning on the web (the
  browser used for checks blocks the camera). Both move to M11.
- Size: `quail.wasm` with the generator, analyzer and QR reader is
  475,146 bytes, 253,386 with `gzip -9`. The budget in ADR 0011 is that
  plus 10 percent.
- Numbers: [benchmarks/web-m10.md](../benchmarks/web-m10.md).

## Owner decisions (2026-11-20)

- Approved as written.
- Without WASM, the web paints square modules from the pure-Dart encoder;
  shapes, silhouettes, logos and exports report `CoreUnavailable`. The
  geometry builder is not ported to Dart.
- CI runs the web tests on headless Chrome; Safari and the iOS PWA are
  checked by hand before each release.
