# ADR 0048: Scan simulator

Status: Accepted (2026-12-26)

## Context

Feature 15 of the roadmap to 1.0: whether a code scans is usually found out
with a phone after printing. Designers want to know before: how much blur,
tilt, glare, darkness and distance a code can take.

## Decision

- `simulateScan(code, text)` renders the code at 8 pixels per module with
  a quarter of its width as margin, then for each `QrCondition` and each of
  its levels, mildest first, damages a copy and reads it with a live
  scanning pipeline (`QrReadPipeline.balanced` by default).
- Conditions, all in plain Dart on grayscale pixels:
  - blur: three box passes, close to a Gaussian, radius in modules;
  - tilt: the code plane turned about its vertical axis and projected
    from a camera 2.5 widths away (a homography, bilinear sampling);
  - glare: a Gaussian highlight a third of the way down, half the image
    wide, that pulls pixels toward white;
  - dim: brightness scaled down with Gaussian sensor noise of 4 levels;
  - distance: area-averaged shrinking to fewer camera pixels per module.
- `QrSimulation.limitOf(condition)` is the worst level that read before
  the first failure. Seeded and deterministic.

## Measurements

`https://example.com/ticket/0042` (version 3, Q), plain and with the dots
preset style, on this Mac: both read up to 0.8 modules of blur, 65 degrees
of tilt, full glare strength, 12% of full light and 1.5 pixels per module;
each run took 160 to 200 ms.

## Consequences

- The simulation is a model, not a camera: lenses, motion blur, rolling
  shutters and real reflections differ. It ranks designs and catches bad
  ones; a phone stays the final test.
- Distance can read again below a failing level, as pixel grids happen to
  line up; the limit stops at the first failure on purpose.
