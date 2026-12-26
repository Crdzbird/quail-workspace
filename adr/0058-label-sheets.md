# ADR 0058: Label sheets

Status: Accepted (2026-12-26)

## Context

Feature 25 of the roadmap to 1.0: stock, assets, tickets and events print
codes by the hundred on sheets of labels, one code per row of a
spreadsheet. `quail_cli` was an empty placeholder.

## Decision

- `quail sheet` in quail_cli (unpublished, run with `dart run`) reads a CSV
  (RFC 4180: quoted fields with commas, line breaks and doubled quotes) or
  takes `--count`, and fills the payload (`--data`) and label text
  (`--text`, `\n` between lines) with `{column}` fields from the header
  row and `{n}`, a running number from `--start`, padded with `{n:4}`.
- `SheetTemplate` describes a sheet in millimetres: page, grid, label size,
  first label corner and pitch. Built in: Avery L7160, L7163 and L7651 on
  A4 and Avery 5160 on US Letter; the test checks each fits its page with
  even margins. The docs ask for a test print with `--outlines`.
- Each label has the code on the left, as large as the label's height
  less padding (2 mm or 8% of the height), with a 2 module quiet zone, and
  the text lines to the right, sized to fit, cut with `...` when too long.
- Output is a PDF with a page per sheet (Helvetica, WinAnsi; characters
  outside Latin-1 print as `?`), built on the PDF writer now shared in
  `package:quail/internal.dart`, or SVG files, one per sheet, which keep
  every character. Modules are drawn as merged horizontal runs.

## Verification

A three row CSV with a quoted comma and accents, rendered by Poppler,
shows the codes, the text and the accents, and quail reads all three codes
from the page. The tests cover the CSV rules, fields and padding, the
templates' margins, page splitting in both formats, and the command end
to end.

## Consequences

- Template sizes come from published sheet sizes; makers' tolerances vary,
  hence the test print.
- The gallery shows the command rather than a demo: quail_cli uses
  `dart:io` and the gallery also builds for the web.
