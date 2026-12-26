# quail_cli

Command line tools for [quail](https://pub.dev/packages/quail) QR codes.
Not published; run it from this repository.

## Label sheets

`quail sheet` lays out one code per label, with text beside it, on a
sheet of labels, as a PDF (one page per sheet) or SVG files.

```bash
dart run bin/quail.dart sheet --csv stock.csv \
  --data 'https://example.com/item/{sku}' \
  --text '{name}\nSKU {sku}\n#{n:4}' \
  --template avery-l7160 --out stock.pdf
```

- `--data` and `--text` take `{column}` fields from the CSV's header row,
  and `{n}` for a running number (`{n:4}` pads it to 4 digits) starting at
  `--start`.
- `--count 100` makes numbered labels without a CSV.
- Templates: `avery-l7160` (A4, 21), `avery-l7163` (A4, 14),
  `avery-l7651` (A4, 65), `avery-5160` (US Letter, 30). Print one sheet
  with `--outlines` on plain paper and hold it against your labels before
  a large run.
- `--ecc` sets the error correction level, medium by default.
- PDF text is Helvetica; characters outside Latin-1 print as `?`. SVG keeps
  every character.

The design is in [ADR 0058](../adr/0058-label-sheets.md).
