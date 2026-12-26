# ADR 0040: Codes that fit the app

Status: Accepted (2026-12-26)

## Context

Feature 7 of the roadmap to 1.0: a code dropped into an app is black on
white whatever the app looks like, turns into a bright square in dark
themes, and says nothing about what it holds unless the app ships a logo.

## Decision

- `QuailThemeData.fromColors(primary:, surface:)` makes brushes and a
  background from an app's colours: on a light surface the code sits on it
  in the primary colour; on a dark surface it sits on a light plate tinted
  with the primary colour, because most scanners read dark modules on a
  light ground far better than the reverse. The foreground is fixed to a
  contrast of 4.5 with `fixContrast` (ADR 0033).
- `QuailTheme` gives that data to every `QuailCode` below it whose brushes
  and background are left at their defaults; codes that set their own keep
  them.
- `QrIcon` names eight icons quail draws itself in code (link, Wi-Fi,
  contact, mail, phone, location, calendar, payment), as an `IconImage`.
  `QrIcon.forContent` picks one from the payload's content type, and
  `QuailLogo.icon` and `QuailLogo.forContent` place it as a tinted, round
  logo through the solver, so the code still scans.

## Consequences

- No image assets and no Material dependency: apps pass their own colours.
- The icons are simple outlines on a 24 unit grid; brand logos still use
  `QuailLogo` with an image.
