# ADR 0089: Code diff

Status: Accepted (2026-12-26)

## Context

Feature 56 of the roadmap to 1.0, final round: a printed menu, a poster
or a label gets a second version, and someone has to check what changed
and that the printer got it right. Two codes look alike to people; a
module by module comparison shows the difference, and the same
comparison against a photo of a proof catches a misprint before the run.

## Decision

- `QrCodeDiff.of(before, after)` lists the modules of `after` whose
  colour differs from `before`, row by row, with their share. Codes of
  different sizes cannot be compared module by module: `resized` is set
  and every module counts as changed. `changedParts` counts the changes
  by what each module is for, from the X-ray model (ADR 0088), so a new
  mask shows up as changed format modules.
- `checkProof(photo, expected)` reads the code in the photo to find its
  corners, samples every module centre through them with the print
  grading sampler (ADR 0062, `samplePhotoGrid`, shared with ADR 0087),
  thresholds halfway between the light and dark levels, and lists the
  modules whose colour differs from `expected`. `QrProofCheck` gives the
  text read, whether the photo read at all, the mismatches, and `passes`
  when it read and every module matched.
- `QuailCodeDiff` in quail_flutter draws a code with chosen modules
  highlighted, dark ones in red and light ones in pale orange: the
  changes of a diff on its later code, or a proof's mismatches on the
  expected code.

## Verification

- Six modules flipped by hand in a version 4 code: the diff lists
  exactly those six (2 data and 4 error correction modules); a code
  against itself lists none; a version 1 code against a version 4 one is
  resized, with all 1089 modules changed.
- `https://example.com/menu/v1` and `.../v2`, version 4, level M, mask
  2: 64 modules changed, 2 data and 62 error correction (one data
  codeword and the error correction of its block), no format or finder
  modules. With mask 5 for v2: 253 modules, including 16 format modules.
- Proof photos, as in the restoration tests (ADR 0087): rendered at 8
  pixels a module, blurred 1 pixel, turned 20 degrees, shrunk to 5
  pixels a module, with sensor noise. A clean proof passed for 20 of 20
  seeds; a proof with the six modules flipped gave exactly those six
  mismatches for 20 of 20 seeds. A proof of v2 checked against v1 reads
  as v2 and its mismatches equal the 64 module diff.
- The diff view of v2 reads back as v2, and its highlighted modules are
  painted in the two highlight colours.

## Consequences

- A proof check needs the proof's code to read, to find the corners;
  a misprint bad enough to stop the reader is reported as unreadable,
  with no module list.
- The sampler takes one sample per module centre: a defect smaller than
  a sixth of a module, or one at a module's edge, can be missed, and
  heavy dot gain or blur can flip modules that were printed right.
- Comparing codes of different versions module by module means nothing;
  `resized` says so instead of guessing an alignment.
