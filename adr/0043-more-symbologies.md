# ADR 0043: More symbologies

Status: Accepted (2026-12-26)

## Context

Feature 10 of the roadmap to 1.0. quail's reader is zxing-cpp, and the
build hook has compiled its other readers on request since ADR 0010
(`formats` user define), but nothing told an app which formats its build
has, asking for them meant rewriting every pass of a pipeline, and no test
read a non-QR symbol.

## Decision

- `compiledFormats()` returns the formats the running build reads. It asks
  the core once per format with an empty 8 by 8 frame: a format left out of
  the build fails with `QR_ERR_FORMAT_NOT_COMPILED`. The answer is cached.
- `QrReadOptions.withFormats` and `QrReadPipeline.withFormats` return copies
  that read the given formats, keeping every other setting.
- The gallery, which is never published, builds with
  `formats: [aztec, datamatrix, pdf417]`; its tests read a Data Matrix, an
  Aztec and a PDF417 symbol made with zxing-cpp 3.2.2's writer, and its
  scanner reads all compiled formats.
- QR stays the only default, so apps that read QR codes only keep the
  smaller library.

## Consequences

- Micro QR and rMQR are not part of `compiledFormats()` until quail reads
  them (roadmap feature 30).
- The size cost of each format is not measured here; apps that care can
  compare their builds.
