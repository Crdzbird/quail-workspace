# Changelog

## 0.0.5-dev.0

- M4: logo solver (ADR 0015) with per-block budget, function pattern checks,
  kept alignment patterns and largest safe size; C ABI 0.4 adds
  `qr_logo_solve` and a `hidden` mask in `qr_geometry_options`.
- Dart: `QrLogo`, `solveLogo`, `QrLogoSolution`, `LogoShape`, `LogoVerdict`;
  `QrRenderer.geometry` takes the excavation mask.

## 0.0.4-dev.0

- M3: C ABI 0.3 with `qr_buffer` results, `qr_status_message`,
  `qr_geometry_build`, `qr_export_svg`, `qr_export_pdf`, `qr_rasterize` and
  `qr_roles`; the build hook compiles the whole core.
- Public Dart API: `QrEncoder`, `QrRenderer`, `QrGeometry`, `QrStyle` and
  style types, `QrExportOptions`, `QrRaster`, `QrRoles`, `QuailException`,
  with isolate variants and an ABI version check.
- `QrSymbol` is now the public value `QrCode`.

## 0.0.3-dev.0

- M2: module roles with codeword and bit per data module; fixed-point
  geometry (ADR 0006) with per-module, connected and liquid shapes, eye and
  alignment styles, circle silhouette; path IR serializer and validating
  parser; deterministic rasterizer (ADR 0007); SVG and PDF exporters.
- Full-size square modules are traced as merged outlines (no seams).

## 0.0.2-dev.0

- M1 encoder: ISO/IEC 18004 Model 2 versions 1-40, levels L/M/Q/H,
  numeric, alphanumeric, byte, Kanji (from Shift JIS) and ECI segments,
  optimal segmentation, automatic and forced masks, typed errors
  (invalid argument, invalid UTF-8, empty payload, capacity exceeded with
  required and available bits).
- Pure-Dart reference encoder with byte-identical output to the C++ core.
- C ABI 0.2: `qr_encode` with versioned option and info structs.
- zxing-cpp builds force-include `quail/compat.h` (missing `<cstdlib>` in
  `librscpp/poly.h` with LLVM 23 libc++).

## 0.0.1-dev.0

- M0 spike: build hook compiles the C++ core and the vendored zxing-cpp
  QR reader; `qr_abi_version` and a grayscale decode spike over FFI.
