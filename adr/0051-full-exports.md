# ADR 0051: Full exports

Status: Accepted (2026-12-26)

## Context

Feature 18 of the roadmap to 1.0: the core's SVG and PDF export (ADR 0006)
takes solid colours, palettes and one linear gradient (SVG only), and
knows nothing of logos. What `QuailCode` draws, with radial gradients and
an embedded, clipped, tinted logo, could only leave the app as a PNG.

## Decision

- `codeSvg(code)` and `codePdf(code)` in quail_flutter plan the code the
  way the widget does (logo image resolved, artwork cells, logo fit) and
  write the core's path geometry themselves, in Dart.
- SVG: background (rectangle with corner radius, or the silhouette
  outline), each layer as a path with its fill rule, palette layers per
  subpath, linear and radial brushes as `userSpaceOnUse` gradients defined
  once per brush, and the logo as a PNG data URI with both `href` and
  `xlink:href`, clipped by a mask of its shape minus the alignment
  patterns it overlaps. A tinted logo is the data brush seen through an
  alpha mask of the image.
- PDF 1.4, uncompressed (no zlib on the web): the same drawing with the
  page transform, quadratic curves raised to cubic, gradients as axial or
  radial shading patterns (stitching functions for more than two
  colours), and the logo as an RGB image with its alpha as a soft mask,
  clipped by its shape intersected with the page minus the alignment
  areas.
- Sweep, image and shader brushes fall back to their first colour; PDF
  ignores colour alpha and tints logos with the data brush's first colour;
  motion and background images are left out. The docs say so.

## Verification

SVGs of a linear gradient with circles, a radial gradient on a rounded
background, a gradient-tinted icon logo and a text logo, rendered by
headless Chrome, and PDFs of the first three, rendered by macOS PDFKit and
by Poppler, all read back with quail. Poppler's `pdfinfo` and
`pdfimages` accept the files; the tests check that every cross-reference
offset points at its object.

## Consequences

- PDFs with large logos are bigger than compressed ones would be.
- The core's own `toSvg` and `toPdf` stay for plain codes and the CLI.
