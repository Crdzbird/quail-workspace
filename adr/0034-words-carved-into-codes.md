# ADR 0034: Words carved into codes

Status: Accepted (2026-12-26)

## Context

Feature 1 of the roadmap to 1.0 (`docs/roadmap-1.0.md`): a short label such
as "SCAN ME", a table number or a price, set in a font and cut into the
modules, so a code says what it is for.

## Decision

- `TextImage` (quail_flutter) is an `ImageProvider` that draws one line of
  text in a `TextStyle`, transparent around the glyphs.
- `QuailLogo.text(text, {style, share, tint})` makes a logo of it: as wide
  as `share` of the symbol (0.4 by default), as tall as the text, tinted
  with the data brush unless `tint` is false.
- Everything else is the logo machinery: the artwork knockout of ADR 0031
  clears only the modules around the glyphs, and the solver picks the
  version and level where the label fits the error correction budget, so
  the code still scans.

## Consequences

- A label costs as much error correction as a logo with the same glyphs:
  long words need a larger code. The share sizes it; the widget grows the
  code or shrinks the label as for any share logo.
- Exports (SVG, PDF) do not carry the label yet: they carry no logo at all
  until roadmap feature 18 (full exports).
