# ADR 0003: Decoder backend and in-house matrix decoder scope

Status: Accepted (2026-11-19)

## Context

The reader needs a robust detector and decoder now, and a second-chance path
for styled codes that zxing-cpp misses (zxing-cpp#1120, #805). Section 13 of
the session prompt lists zxing-cpp as a test-only decoder while R10 and R13
ship it inside the reader. The owner resolved this: ship it inside the reader
when needed.

Facts checked on 2026-11-19 against zxing-cpp v3.1.1 (commit
`287c85df6f961c8efbfb5ffd736cd9457b8b890e`, Apache-2.0):

- The core uses C++ exceptions internally (178 `throw` or `try` sites) and no
  `dynamic_cast` or `typeid`.
- With `ZXING_WRITERS=OFF` the zint dependency is not used.
- A QR-only reader built by zxing-cpp's CMake at `-O3` is about 470 KB on
  macOS arm64 after `strip -x`. Size flags and dead stripping are not yet
  applied; ADR 0011 records the real budget.

## Decision

- Vendor zxing-cpp v3.1.1 (`core/src` and `LICENSE` only) under
  `quail/third_party/zxing-cpp/` as the default `IDecoderBackend`.
- Compile with exceptions enabled and RTTI disabled. Every `extern "C"`
  function catches all exceptions and returns an error code, so no exception
  crosses the C ABI.
- The in-house second-chance path covers QR Model 2 only: grid estimation
  from finder, alignment and timing patterns, module-centre sampling, then the
  encoder's own tables for format, version, unmasking, codeword extraction
  and Reed-Solomon correction. It accepts a result only after Reed-Solomon
  validation succeeds.
- The in-house decoder may use erasure decoding when a `StyleHint` names
  excavated modules, which doubles the correction budget for known positions.
- Generator-only builds (`user_defines: quail: reader: false`) compile no
  zxing-cpp source.

## Consequences

- One third-party runtime dependency in the reader, none in the generator.
- Upstream updates (v3.2.0 stable when released) require re-running the
  manifest generator and the reader corpus before the pin moves.
