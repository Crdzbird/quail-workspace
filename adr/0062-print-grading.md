# ADR 0062: Print grading

Status: Accepted (2026-12-26)

## Context

Feature 29 of the roadmap to 1.0: packaging and logistics grade printed
codes A to F under ISO/IEC 15415 with calibrated verifiers. Designers and
small printers have a phone, and want to know whether a print run is
good before it ships.

## Decision

- `gradePrint(photo)` reads the code with the still image pipeline, maps
  module centres through the symbol's corners (the reader reports the
  symbol's exact outer corners) and samples each, with a small window of a
  sixth of a module, plus a ring of quiet zone.
- It measures what a photo can show, with ISO/IEC 15415's thresholds:
  - decode: F when the code does not read;
  - symbol contrast, the 95th percentile of all samples minus the 5th of
    the symbol's (A 0.70, B 0.55, C 0.40, D 0.20);
  - modulation, the 10th percentile of each module's distance from the
    middle threshold relative to half the contrast (A 0.50, B 0.40,
    C 0.30, D 0.20), a simplification of the standard's per codeword
    grading;
  - axial non-uniformity from the corner distances (A 0.06, B 0.08,
    C 0.10, D 0.12, at most);
  - unused error correction from the reader (A 0.62, B 0.50, C 0.37,
    D 0.25);
  - fixed pattern damage as the count of finder, separator and timing
    modules of the wrong colour, on quail's own scale (A none, B 1, C 2,
    D 4).
- `QrPrintGrade` gives each value and grade and the overall grade, the
  worst one. Grid non-uniformity, reflectance margin and calibrated
  reflectance need a verifier's optics and are left out; the docs say
  this is a guide, not a certification.

## Verification

A clean rendering grades A with contrast 1 and no pattern damage; grey
ink on grey paper grades C for contrast; a 10% stretch gives an axial
non-uniformity near 0.095, C; five blots on data modules leave half the
error correction, B overall; an empty frame is F.

## Consequences

- Phone photos vary with light; results compare prints under the same
  light better than they certify one.
