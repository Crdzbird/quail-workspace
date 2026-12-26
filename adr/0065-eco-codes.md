# ADR 0065: Eco codes

Status: Accepted (2026-12-26)

## Context

Feature 32 of the roadmap to 1.0, second wave: codes printed by the
million (receipts, packaging, tickets) spend ink on every dark module.
Smaller or rounder modules use less, but go too far and the code stops
scanning. Nobody can tell by eye where the safe edge is; quail's analyzer
(ADR 0022) and safe envelope can.

## Decision

- `inkCoverage(geometry, size)` measures the ink of a styled code from
  its raster: the core rasterizes the geometry at 8 pixels per module and
  every pixel inside the symbol counts by its darkness, so the smoothed
  edges of round shapes count in part. The quiet zone is left out.
- `ecoCode(code, text)` searches the look that uses the least ink. Every
  module shape (`shapes`, all ten by default) is tried at every scale
  from 1 down to 0.3 in steps of 0.05, 150 candidates, on the caller's
  `style` with its eyes kept and its pattern dropped. A candidate counts
  only when it is inside the safe envelope and the analyzer's score is at
  least `minScore`, 60 by default: every check then sits at least 100
  points past its warning threshold (500). That is the envelope the
  style fixer of ADR 0033 aims for, plus a margin.
- Candidates are taken from the least ink up, ties to the higher score,
  until one reads back with quail's reader from rasters at 2 and 4
  pixels per module. When none does, the caller's style comes back with
  `reads` saying whether it read.
- The result, `QrEcoCode`, carries the style, its ink, the ink of classic
  full squares, the score, whether it read, and `saving`, the ink saved
  as a share of the classic ink.

## Verification

- Classic squares ink exactly their share of dark modules (to 1e-9), so
  the measure matches the definition.
- Three payloads, measured by the tests on 2026-12-26: version 2, rounded
  modules at scale 0.8, ink 0.396 against 0.541 for classic squares, a
  saving of 26.7%; version 3, rounded 0.8, 0.352 against 0.499, 29.5%;
  version 5, rounded 0.8, 0.342 against 0.519, 34.1%. Each scored 61.
- Every result is inside the envelope, its score is the analyzer's own,
  and it reads back with quail's reader at 2, 4 and 8 pixels per module.
- A stricter margin (`minScore` 70) never saves more than a looser one
  (50). The tests run on the VM and in Chrome with dart2js and dart2wasm.

## Consequences

- Ink is measured as area on an ideal raster. Real presses spread ink
  (dot gain) and paper soaks it up, so printed savings differ; the
  relative order of looks should hold.
- Finder and alignment patterns keep the caller's eye style; they hold
  little of the ink: on one test code with square modules at 0.8, eye
  shapes moved the ink between 0.405 and 0.420.
- Connected and liquid shapes ignore the scale, so their 15 candidates
  are the same look; the search costs them nothing but time.
- The margin is the analyzer's judgement, not a camera test. The read
  back is a sharp raster; `simulateScan` (ADR 0048) can check blur and
  dim light on top.
