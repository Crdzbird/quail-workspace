# ADR 0042: Preset library

Status: Accepted (2026-12-26)

## Context

Feature 9 of the roadmap to 1.0: quail offers many shapes and fills, but
choosing a combination that looks good and still scans is left to every
app.

## Decision

- `QrPreset` is a named look: a `QrStyle`, `QuailBrushes` and a
  `QuailBackground`, with `code(data, logo:)` to draw a code in it.
- `QrPresets.all` is ten shapes (classic, rounded, dots, liquid, connected,
  diamonds, bars, columns, chain, squircle) in five palettes (ink,
  midnight, forest, sunset, plum): 50 presets, named `<shape> <palette>`,
  found with `QrPresets.named`.
- The tests check every preset: its style is inside the safe envelope, its
  colours have at least 4.5:1 contrast, and its rendered code reads back.

## Consequences

- Adding a shape or palette adds five or ten presets, all under the same
  tests.
- Preset names are part of the API: renaming one is a breaking change.
