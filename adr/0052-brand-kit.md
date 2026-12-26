# ADR 0052: Brand kit

Status: Accepted (2026-12-26)

## Context

Feature 19 of the roadmap to 1.0: matching a code to a brand means picking
colours that still contrast, shapes that suit the logo, a ground and a
logo size. Most people start from nothing but their logo.

## Decision

- `brandFromLogo(image)` decodes the logo once and samples its visible
  pixels (alpha of half or more) on a grid of up to 64 by 64.
- Colours: pixels fall into 4 bit per channel buckets, near whites are
  skipped, and buckets rank by count weighted up to three times by
  saturation, so a brand colour beats a large grey. The strongest colour
  and the next one at least 30 degrees of hue away (or a darker shade of
  the first) become a linear gradient, each fixed to 4.5:1 with
  `fixContrast` on a ground of white tinted 6% toward the first.
- Shapes: the share of the logo's visible bounding box it fills picks the
  preset shapes: 0.9 or more connected (angular logos), 0.7 or more
  rounded, less dots (sparse or ring-like logos).
- Logo: a quarter of the width by default, with the logo's aspect, a
  circle for logos filling under 0.8 of their box and a rounded rectangle
  otherwise, wrapped by the code through its artwork (ADR 0031).
- The result is a `QuailBrand` with the palette, the choice of shapes and
  `code(data)`.

## Verification

Drawn test logos, a round orange and blue badge, a green and yellow
square and a purple ring, get rounded, connected and dots shapes; the
badge's palette leads with its orange; every gradient colour reaches 4.5:1
on the ground; and each brand's code reads back from a rendered PNG.

## Consequences

- The choices are heuristics with fixed thresholds, meant as a strong
  start; every part of the brand can be replaced.
