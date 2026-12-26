# ADR 0035: Display mode

Status: Accepted (2026-12-26)

## Context

Feature 2 of the roadmap to 1.0: codes are often shown on a phone to be
scanned by another phone (Wi-Fi, tickets, contacts), which needs a large
code, a light margin, a light surface in dark mode and a bright screen, and
apps want to share the code as an image.

## Decision

- `QuailDisplay` shows a `QuailCode` at 80% of the smaller side of the
  space it gets, inside the safe area, on a light surface (white by
  default) whatever the theme, with an optional title and caption.
- `DisplayBrightness` raises the screen while the display is mounted and
  restores it after. quail_flutter has no platform code, so apps implement
  it with the brightness plugin they already use; quail adds no plugin
  dependency.
- `codePng(code, size: 1024)` renders a `QuailCode` (background, brushes,
  logo with its artwork and tint) to PNG bytes for a share sheet or a file,
  without a widget tree. Motion is not part of the image.

## Consequences

- Sharing needs the app's own share plugin; quail gives it the bytes.
- Keeping the screen awake is left to the app for the same reason.
