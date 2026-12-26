# Changelog

## 1.0.0

- `QuailWeb.pageImages()`: images pasted into or dropped onto the page
  (ADR 0045).
- First stable version, built from quail 1.0.0.

## 0.1.0-dev.2

- The module is built from quail 0.1.0-dev.2 (C ABI 0.17, logos that
  follow their artwork).

## 0.1.0-dev.1

- First version for pub.dev: a README and an example, with the built
  `quail.js` and `quail.wasm` in the package. Depends on `quail` by version.
- The version jumps from 0.0.4 to match `quail`.

## 0.0.4-dev.0

- The module is built from quail 0.1.0-dev.0 and no longer exports the M0
  spike call.

## 0.0.3-dev.0

- The module is built with Emscripten 7.0.5 and zxing-cpp 3.2.2;
  `tool/build_wasm.sh` stops when another Emscripten major is installed.
- Link-time optimisation: `quail.wasm` is 500,452 bytes (508,255 before),
  although zxing-cpp 3.2 alone would add 25,809.

## 0.0.2-dev.0

- `QuailWeb.ensureInitialized` loads the quail core in a Flutter web app
  from this package's assets: `quail.js`, `quail.wasm` (now the whole
  core: generator, analyzer and QR reader) and `quail_reader_worker.js`.
- Breaking: `QuailWasm` and the M0 spike call are gone; the loader lives
  in `quail`.

## 0.0.1-dev.0

- M0 spike: loads the WASM build of the quail core and runs the grayscale
  decode spike in the browser.
