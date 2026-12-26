# ADR 0071: Nested codes

Status: Accepted (2026-12-26)

## Context

Feature 38 of the roadmap to 1.0, second wave: one printed square that
carries two links, a general one read from across a room and a specific
one read up close, such as a shop's page from the street and a product's
page at the shelf. A small code inside a big one does this, because a
camera far away cannot resolve the small code's modules.

## Decision

- `nestCodes(outer, inner)` encodes the outer code at level H and clears
  its centre through the logo solver (ADR 0015): a square `QrLogo` with
  no padding and alignment patterns not kept, as large as `solveLogo`
  allows within half of each block's correction, odd so that it ends on
  module edges around the odd-sized symbol. The inner code, at level M
  by default, with a quiet zone of 2 of its own modules, fills the square.
- The outer version is `outerVersion` when given; otherwise it is the
  smallest from the payload's own whose square takes at least
  `minShare` (0.2) of the outer width. Versions with an alignment pattern at the centre (ADR
  0031) cannot be cleared there and are skipped; an `ArgumentError` says
  when no version up to 40 qualifies.
- `QrNestedCode` gives `darkAt`, `darkRuns` (horizontal runs of both
  codes in outer modules), `rasterize` (two by two samples a pixel) and
  `toSvg` in millimetres, in the style of `outlineSvg`.
- `QuailNestedCode` in quail_flutter paints the runs with quail's brushes,
  like `QuailPictureCode` (ADR 0064).

## Verification

Measured with `quail/tool/nested_study.dart`, outer
`https://example.com/far` (version 3 at level H) and inner
`https://example.com/near` (version 2 at level M), with quail's still
image pipeline, which reports every code it finds.

The square the solver allows, as a share of the outer width:

| Outer version | Square | Share |
|---|---|---|
| 3 | 5 | 17.2% |
| 4 | 7 | 21.2% |
| 5 | 9 | 24.3% |
| 6 | 13 | 31.7% |
| 7 to 13, 21 to 27, 35, 37, 38, 40 | none | |
| 14, 15, 16 | 15 | 20.5%, 19.5%, 18.5% |
| 17, 18, 19 | 19 | 22.4%, 21.3%, 20.4% |
| 20 | 23 | 23.7% |
| 28 to 34 | 15 to 23 | 10.9% to 15.0% |
| 36, 39 | 3 | 1.9%, 1.7% |

Reads of the whole image rendered at 16 pixels per outer module and
shrunk, and of a crop of the square with one outer module around it:

| Outer version | Inner module | Both read down to | Only the outer, down to | Crop reads the inner down to |
|---|---|---|---|---|
| 3 | 0.17 outer module | 8 px a module | 1.5 | 2 px an inner module |
| 4 | 0.24 | 6 | 1.2 | 2 |
| 5 | 0.31 | 6 | 1.2 | 1.5 |
| 6 | 0.45 | 3 | 1.5 | 1.5 |

Between those two sizes only the outer code read. At 1.2 pixels a
module, the smallest tried, nothing read at versions 3 and 6. The crop
never read the outer code.

Tests check that the outer code is level H, that the solver cleared
exactly the square, that `darkAt` follows the outer modules outside it
and the inner modules inside, that the whole rendering reads both
links, that shrunk to 3 pixels per outer module only the outer link
reads, that the crop reads only the inner link, that the SVG carries one
subpath per run, and that a capture of `QuailNestedCode` reads the same
way.

## Consequences

- At middle distances both codes are in sight: a still image pipeline
  returns both, a live scanner the one it finds first. The links should
  suit either reading.
- The cleared square uses up to half of the correction of the outer
  code's blocks, so the outer code has less left for blur and damage
  than a plain level H code, and a logo cannot be added as well.
- Shares above 30% need version 6; longer outer payloads get smaller
  squares, and payloads that need version 21 or more get less than 20%,
  so the default `minShare` refuses them unless `outerVersion` or a
  smaller `minShare` is given.
