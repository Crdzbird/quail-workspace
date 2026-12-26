# ADR 0044: Batch scanning

Status: Accepted (2026-12-26)

## Context

Feature 11 of the roadmap to 1.0: stock counts, event check-in and asset
audits scan many codes in a row and need a list at the end, without
repeats, that opens in a spreadsheet.

## Decision

- `QrBatch` (package `quail`, pure Dart) keeps each distinct code once, keyed
  like the scan tracker (format and payload), in the order first scanned,
  with a count and the first and last scan time. `add` takes a
  `QrReadResult`, so a batch fills from the camera or from still images.
- `toCsv()` writes RFC 4180 CSV with a header row and ISO 8601 UTC times.
  Cells that start with `=`, `+`, `-`, `@`, a tab or a carriage return are
  prefixed with `'`, so a scanned payload cannot run as a spreadsheet
  formula (CSV injection).
- `ScanBatch` (package `quail_flutter`) listens to a `ScannerController`'s
  `CodeAppeared` events, adds each to a `QrBatch`, notifies listeners, and
  calls `onNew` for codes not seen before, for a sound or a tick.

## Consequences

- A code that leaves the frame and comes back is counted again, not listed
  again.
- Saving or sharing the CSV is left to the app; quail has no file or share
  dependency.
