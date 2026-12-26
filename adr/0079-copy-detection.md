# ADR 0079: Copy detection

Status: Accepted (2026-12-26)

## Context

Feature 46 of the roadmap to 1.0, second wave: a photocopy of a printed
code scans exactly like the original, so a code alone cannot tell a
genuine label from a copied one. Fine random noise survives one print
but loses detail with every scan and reprint, so a phone photo of an
original keeps more of it than a photo of a copy. This is how copy
detection patterns work on packaging.

This feature is tuned only on simulation. Its threshold and its
separation come from a model of printers, copiers and cameras, not from
real prints; it must be measured on real prints, copies and phones
before anyone relies on its verdict.

## Decision

- `copyProtect(text, secret)` encodes the text at level H, at the
  smallest version from its own where a centred square of `box` modules
  (7, odd, no padding, alignment patterns not kept) fits within half of
  each block's correction through `solveLogo`, the logo machinery of
  ADR 0015 and 0031. The square holds `box * cellsPerModule` cells
  across (4 a module), each dark or light from the bits of HMAC-SHA256
  of the secret over the text and a block counter (the synchronous pure
  Dart HMAC of `package:cryptography`). Without the secret no one can
  draw a fresh, sharp patch; a forger can only copy a printed one.
- `QrCopyCode.rasterize(pixelsPerCell)` draws the code pixel exact, to
  print where a cell is one or a few printer dots.
- `checkCopy(photo, secret)` reads the code with the still image
  pipeline, derives the expected code and patch again from the decoded
  text (a code of another version, or too long to carry a patch, scores
  0), maps every cell centre through the
  symbol's corners with `QrHomography`, as `gradePrint` does (ADR 0062),
  and samples it bilinearly from four `lumaAround` reads; both come
  through `package:quail/internal.dart`.
- The plain correlation of the samples with the pattern falls as much
  with camera blur as with copying (below). The score is instead the
  multiple correlation of the inner cells with a linear model of each
  cell's expected tone and the mean tones of its four edge and four
  corner neighbours: a camera's symmetric blur only mixes neighbours,
  which the model absorbs, while a copy's thresholds flip and merge
  cells, which it cannot. `QrCopyCheck` gives the text, the score, the
  plain correlation and the verdict: original from a score of 0.95,
  copy below it, unreadable when the code does not read.
- The simulation (`copy_simulation.dart`, not exported) prints by
  blurring 1 printer dot (three box passes), adding Gaussian noise of 40
  gray levels and thresholding; photographs by blurring, resampling by
  area and adding noise; and copies by scanning (a blur and noise of 8
  levels), thresholding and printing again.

## Verification

Measured with `quail_trust/tool/copy_study.dart`:
`https://example.com/item/0001` (version 4, a 7 module square, 28 cells
across) printed at 4 dots a cell, 8 trials per capture quality, each a
new print, photographed at 4, 3, 2, 1.5 and 1 camera pixels a cell
(the noise 12 rows at 3 and 2). Scores, lowest to highest:

| Camera blur, noise | Originals | Copies, scan blur 1 dot | Copies, sharp scan |
|---|---|---|---|
| 1 dot, 4 levels | 0.962 to 0.985 | 0.913 to 0.936 | 0.940 to 0.962 |
| 2 dots, 4 levels | 0.963 to 0.984 | 0.906 to 0.936 | 0.939 to 0.962 |
| 3 dots, 4 levels | 0.933 to 0.963 | 0.883 to 0.911 | 0.876 to 0.938 |
| 2 dots, 12 levels | 0.937 to 0.970 | 0.902 to 0.932 | 0.936 to 0.955 |

- With a scan blur of 1 dot, the lowest original scored above the
  highest copy at each of the 17 capture qualities, and no copy reached
  the 0.95 threshold. With a sharp scan, 14 of 17 qualities separated;
  at 3 dots of blur and 2 pixels a cell, and at noise 12, they overlap,
  and sharp copies reached 0.962, above the threshold.
- At the threshold every original passed with up to 2 dots of camera
  blur and noise 4; with 3 dots of blur or noise 12, some originals
  scored as low as 0.933 and would be called copies.
- The plain correlation of originals fell from 0.825 to 0.919 at 1 dot
  of camera blur to 0.466 to 0.502 at 3 dots, below copies at 1 dot
  (0.648 to 0.741), so no single threshold on it works across cameras.

Tests check that the pattern is deterministic and changes with the
secret and the text (about half the cells), that the solver cleared
exactly the 49 modules of the square and the code reads, that simulated
photos of originals pass and of copies fail, that a perfect rendering
scores above 0.99, and that a wrong secret, a code without a patch, a
code too long for level H and an empty frame fail.

## Consequences

- Tuned only on simulation, again: real printers, papers, inks,
  copiers and phone cameras (sharpening, compression, focus) differ
  from the model. Set the threshold from real originals and copies made
  on the press in use before trusting a verdict.
- A careful forger with a sharp scanner and a printer as fine as the
  original's can pass, as the sharp scan rows show; the patch only
  raises the cost of copying.
- The patch must be printed at the press's finest reliable dot, and it
  uses half of the correction of the blocks it covers, like a logo.
- Whoever holds the secret can draw patches, so checking belongs on a
  server, not in an app that ships the secret.
