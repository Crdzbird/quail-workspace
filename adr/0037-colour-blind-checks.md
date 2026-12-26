# ADR 0037: Colour-blind checks

Status: Accepted (2026-12-26)

## Context

Feature 4 of the roadmap to 1.0: the contrast guard and the safe envelope
judge colours by their WCAG luminance ratio for typical vision. About one
man in twelve sees colour differently, and a red that reads on a dark
background for most people can lose much of its luminance without red
cones.

## Decision

- `QrColorVision`: typical, protanopia, deuteranopia and tritanopia.
- `simulateColorVision(color, vision)` applies the matrices of Machado,
  Oliveira and Fernandes (2009) at full severity in linear sRGB.
- `colorVisionContrast(foreground, background)` gives the worst ratio for
  each kind of vision, like `brushContrast` does for typical vision.
- The gallery shows a red code on near black: 3.82:1 for typical vision,
  2.71:1 for protanopia.

## Consequences

- The default contrast guard still judges typical vision; apps that care
  check `colorVisionContrast` too, or fix colours with `fixContrast` to a
  ratio that holds for every kind.
- Anomalous trichromacy (partial loss) is not simulated separately; full
  severity is the worst case.
