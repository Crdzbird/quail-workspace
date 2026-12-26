# ADR 0038: Auto zoom and torch

Status: Accepted (2026-12-26)

## Context

Feature 5 of the roadmap to 1.0: the reader already works out when a code
is too small (with the zoom factor that would fix it) and when a frame is
too dark (ADR 0018, R18), but only shows hints; the person scanning has to
pinch and find the torch.

## Decision

- `QrHintPolicy` gains `autoZoom` and `autoTorch`, both off by default so
  scanners behave as before.
- With `autoZoom`, the scanner multiplies the source's zoom by the
  advisor's suggested factor, within the source's range, at most once per
  0.8 seconds and only for steps of 0.1 or more, so the preview does not
  pump.
- With `autoTorch`, the scanner turns the torch on when the debounced
  "more light" hint holds; it never turns it off by itself, which would
  flicker as the light changes what the camera sees.
- Apps turn them on with `ScannerController.setHintPolicy`. Sources that
  cannot zoom or have no torch are left alone.

## Consequences

- The gallery's Scanner tab turns both on; behaviour on real cameras was
  not measured for this record.
