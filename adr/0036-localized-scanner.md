# ADR 0036: Localized scanner

Status: Accepted (2026-12-26)

## Context

Feature 3 of the roadmap to 1.0: every line `QuailScanner` showed or
announced was English and hard-coded, in the message view, the controls,
the zoom slider and the screen reader announcement.

## Decision

- `ScannerStrings` holds every line, with English defaults, so an app can
  override any one; `ScanHintStrings` holds what each `ScanHint` asks of the
  person scanning, for feature 5 (the accessible scanner).
- Built in: English, Spanish, French, German, Portuguese and Italian,
  chosen with `ScannerStrings.forLocale`; other languages fall back to
  English.
- `QuailScanner(strings: ...)` sets the lines; without it the scanner uses
  the built-in lines of the app's locale. Its widgets read
  `ScannerStrings.of(context)`, which looks up the nearest `QuailScanner`.

## Consequences

- No new dependency: the lines are plain Dart, not `intl` or ARB files.
- Translations were written for this release and should be checked by
  native speakers before 1.0 is published.
