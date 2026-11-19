# ADR 0005: Determinism and encoder interpretation rules

Status: Accepted (2026-11-19)

## Context

R2 requires byte-identical matrices, SVG and path data on every platform. The
encoder exists twice (C++ core and the pure-Dart reference used as a web
fallback and test oracle, ADR 0004), so both must take the same choices
wherever ISO/IEC 18004 leaves room. Implementations disagree in a few places;
for example, they count the finder-like penalty (N3) differently, so the same
input can get a different automatic mask from different libraries.

## Decision

Arithmetic:

- The encoder (segmentation, Reed-Solomon, placement, masking, penalties) uses
  integers only. No floating point type appears in `src/encoder/`.
- Geometry and export determinism (fixed point or integers) is decided in
  ADR 0006 before M2.

Interpretation rules, identical in C++ and Dart:

1. Optimal segmentation is a dynamic programme over characters with costs in
   sixths of a bit: numeric 20 per character, alphanumeric 33, byte 48 per
   UTF-8 byte, and a mode header of 6 x (4 + character count bits). Modes are
   tried in the order byte, alphanumeric, numeric and a later mode replaces an
   earlier one only when strictly cheaper. The plan is computed once per
   version group (1-9, 10-26, 27-40) and the exact bit length decides the
   version.
2. Version: the smallest version in `[min_version, max_version]` that fits.
   ECC boost (on by default) raises the level to the highest one that still
   fits that version.
3. ECI: with the default `auto` policy, text containing any non-ASCII
   character gets an ECI 26 (UTF-8) header. `always` adds it to all text,
   `never` omits it. Binary payloads never get an ECI header.
4. Kanji mode: supported for segments built from Shift JIS byte pairs. The
   automatic segmenter does not choose Kanji mode for Unicode text in v1,
   because that needs a Unicode to JIS X 0208 table whose source and licence
   are not yet chosen. Tracked as an open item for M1 review.
5. Penalties follow ISO/IEC 18004:2015 section 7.8.3 with these readings:
   N1 adds 3 + (run - 5) for every run of 5 or more same-colour modules in a
   row or column; N2 adds 3 for every 2x2 same-colour block; N3 adds 40 once
   for every dark-light-dark-dark-dark-light-dark run sequence with run
   lengths n, n, 3n, n, n (n >= 1) that has a light run of at least 4n on
   either side, where modules outside the symbol count as light; N4 adds
   10 x floor(|20 x dark - 10 x total| / total).
6. Format information is drawn before the penalty is measured. The lowest
   penalty wins; ties go to the lowest mask number.
7. Remainder bits are light before masking.
8. An empty payload is rejected with `empty_payload`. ISO/IEC 18004 allows a
   symbol without data, but zxing-cpp v3.1.1 returns no result for it, so it
   would look broken to most readers.

## Consequences

- Automatic masks can differ from other encoders that count N3 differently.
  The differential tests force the mask when comparing matrices with another
  encoder, and report the automatic agreement rate separately.
- Any change to these rules changes output and therefore requires new golden
  files and a minor version bump of the C ABI.
