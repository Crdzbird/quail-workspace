# Changelog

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
