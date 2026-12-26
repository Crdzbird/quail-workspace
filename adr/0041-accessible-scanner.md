# ADR 0041: Accessible scanner

Status: Accepted (2026-12-26)

## Context

Feature 8 of the roadmap to 1.0: the scanner shows hints on screen (move
closer, more light, hold steady) and announces a found code, but a person
who cannot see the preview gets no guidance while aiming.

## Decision

- `HintVoice` listens to the scanner's debounced hints and announces each
  hint that newly appears through `SemanticsService.sendAnnouncement`, in
  the scanner's language (`ScanHintStrings`, ADR 0036), at most once every
  two seconds, with a selection-click haptic when haptics are on.
- `ScannerFeedback.speakHints`: null (the default) speaks while a screen
  reader is on (`MediaQuery.accessibleNavigation`); true or false forces it.
- `QuailScanner` creates the voice with the scanner and disposes it with
  it; apps need no code.

## Consequences

- Hints already in force are not repeated; a hint that goes and comes back
  is announced again after the quiet time.
- Directions to the code ("move left") are not given: frames can be
  rotated and mirrored, and a wrong direction is worse than none.
