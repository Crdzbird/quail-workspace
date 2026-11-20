# Changelog

## 0.0.2-dev.0

- `QuailWeb.ensureInitialized` loads the quail core in a Flutter web app
  from this package's assets: `quail.js`, `quail.wasm` (now the whole
  core: generator, analyzer and QR reader) and `quail_reader_worker.js`.
- Breaking: `QuailWasm` and the M0 spike call are gone; the loader lives
  in `quail`.

## 0.0.1-dev.0

- M0 spike: loads the WASM build of the quail core and runs the grayscale
  decode spike in the browser.
