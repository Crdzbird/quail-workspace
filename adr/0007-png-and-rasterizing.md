# ADR 0007: PNG output and rasterizing

Status: Accepted (2026-11-19)

## Context

R7 asks for PNG, JPEG and WebP from Flutter's `toImage`, with a core PNG
writer only if justified. The scannability analyzer (R6, M9) must render a
styled code and decode it again, which needs pixels inside the core whatever
happens to PNG. A core PNG writer would need zlib or miniz, a third-party
runtime dependency the generator must not have (R10).

## Decision

- The core contains a small deterministic rasterizer: integer scanline
  filling of the path IR with the even-odd rule and 4 x 4 supersampling,
  producing an 8-bit grayscale coverage buffer. It serves the analyzer, the
  round-trip verifier and the tests.
- The core has no PNG, JPEG or WebP encoder and no compression library.
- Flutter apps get raster formats from `ui.Picture.toImage` and
  `ui.Image.toByteData` in `quail_flutter`.
- `quail_cli` writes PNG with `package:image` from the core's raster buffer.

## Consequences

- The generator stays free of third-party runtime dependencies.
- CLI PNG output uses the core rasterizer, so it can differ slightly from
  Flutter's antialiasing; the scannability checks are run on both paths.
