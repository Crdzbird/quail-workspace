# ADR 0060: Code designer

Status: Accepted (2026-12-26)

## Context

Feature 27 of the roadmap to 1.0: apps that let their users make codes, for
a shop, a menu, an event, each build their own designer, and few tell the
user whether the result will scan.

## Decision

- `QuailDesigner(data:, initial:, onChanged:)` in quail_flutter shows a
  live preview, the preset shapes (ADR 0042) and palettes as chips, an
  icon switch (ADR 0040), and a verdict line.
- `QuailDesign` is the choice, by preset names and the icon flag, with
  `code(data)` to draw it anywhere.
- `designVerdict(design, data)` renders the code to a PNG, reads it back
  with quail's reader, measures the worst contrast and checks the safe
  envelope; the designer runs it after every change and announces the
  result in a live region, so screen reader users hear it.
- Chips are plain widgets, at least 44 points tall, announced as
  selectable buttons with their state; quail_flutter keeps its rule of no
  Material dependency, so the designer fits any app's design language
  around it.

## Verification

Widget tests tap shape, palette and icon chips by their semantic labels,
check the design reported and the code drawn, and check the selected
state; a chain shapes, forest palette design reads back, inside the
envelope, at 4.5:1 or more.

## Consequences

- The designer offers presets only; apps wanting free colour choice build
  on `fixContrast` and `QrStyleFixer` (ADR 0033) instead.
