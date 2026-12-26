# ADR 0033: Fixing risky styles and sizing prints

Status: Accepted (2026-12-26)

## Context

Before 1.0 the owner asked for features that set quail apart
(2026-12-26). quail already says why a style is risky (the analyzer, ADR
0022, and the safe envelope) but leaves the fix to the user, and nothing
answers the question designers ask most: how large to print a code.

## Decision

- `QrStyleFixer(code: code).fix(style, logo: logo)` returns a
  `QrStyleFix`: the fixed style and logo, every `QrStyleChange` in words,
  and what is left. For each envelope violation it tries candidates from
  the smallest change up (a scale raised to its bound, corner radii capped
  at 1.5, a dotted frame made square, flower and petal balls made round,
  pattern settings back to their defaults, the quiet zone raised to 2) and
  keeps the first the core's own envelope check accepts, so it follows the
  bounds wherever they move. A logo past its budget shrinks to the largest
  size the solver accepts at a budget of one half.
- With a code, the fixer then raises the data module scale a tenth at a
  time until the analyzer judges the ink ok: the envelope says a style
  decodes in the regression suite, the analyzer's ok leaves a margin, and a
  fix should leave a margin.
- `fixContrast` and `fixBrushContrast` (quail_flutter) move colours toward
  black on light backgrounds and toward white on dark ones, just far enough
  to reach a ratio of 4.5 by default (WCAG AA; the envelope asks for 3).
- `QrPrintCheck` sizes prints from a `QrCamera`: a module `s` wide at
  distance `d` covers `s * f / d` pixels, where `f` is the camera's focal
  length in pixels. A code reads when every module covers the reader's own
  3 pixels (`QrHintPolicy.minModulePixels`) and fits within 90% of the
  frame's short side; with a printer resolution a module also needs 2
  dots. `QrCamera.phone` is a 70 degree lens streaming 720p, as
  quail_camera does by default. Its answers are estimates with these
  stated assumptions; phones also cannot focus closer than about 10 cm.
- The gallery's Fix tab shows risky looks next to their fixes, with the
  changes, and a print size slider.

## Consequences

- Every fixed sample of the tests is inside the envelope, reads back with
  the quail reader and gets the analyzer's ok.
- The fixer changes only the parts the envelope or the ink check name; it
  never changes colours, silhouettes or decoration.
