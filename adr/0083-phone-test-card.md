# ADR 0083: Phone test card

Status: Accepted (2026-12-26)

## Context

Feature 50 of the roadmap to 1.0, final round: whether a code will scan
depends on the phone as much as on the code. Lens charts measure cameras
for photographers; nothing measures what a given phone's scanner can
still read. A printed chart of codes that get harder in known steps
answers it in a minute, with the phone itself.

## Decision

- `QrTestCard.standard()` lays out an A4 page of `QrCardCell`s in rows
  of eight (`QrCardRow`):
  - size: modules of 0.70, 0.50, 0.40, 0.33, 0.27, 0.22, 0.18 and
    0.15 mm;
  - contrast: grey ink at 100, 70, 50, 35, 25, 18, 12 and 8% of black,
    on 0.6 mm modules;
  - printed blur: a Gaussian spread of 0, 0.06, 0.10, 0.14, 0.18, 0.22,
    0.27 and 0.33 mm, on 0.6 mm modules;
  - shapes (left out with `shapes: false`): square, rounded, connected,
    liquid, horizontal bars, circle, diamond and chain modules at
    0.3 mm.
- Every code is version 1 at level M with a 4 module quiet zone, so only
  the row's quantity changes. Its payload names its cell, such as
  `QUAIL CARD S3`, and a caption under it gives the value.
- `testCardSvg` writes vector codes in millimetres, with the blur as an
  SVG `feGaussianBlur` filter. `testCardPdf` writes the same page with
  the PDF writer of ADR 0058: vector codes in grey ink, and the blurred
  cells as uncompressed greyscale images of 12 pixels per millimetre,
  made by the same blur as the simulator (three box passes of a radius
  matching the spread). The card says to print at 100% with no fit to
  page: the millimetres only hold then.
- `QrCardLimits.of(card, payloads)` takes the payloads a phone read and
  reports, per row, the hardest cell read before the first one missed,
  as `QrSimulation.limitOf` does (ADR 0048): the smallest module in
  millimetres, the lowest contrast and the most blur, null when the
  first cell was missed, and the list of shapes read.
- `cardCellPrint` gives a cell as printed (rendered, faded, resampled to
  the print resolution and blurred), and `scanTestCard(card, phone)`
  points a simulated `QrCardPhone` at each cell in turn: the cell
  printed at 20 pixels per millimetre with 2 mm of paper around it,
  resampled to the phone's pixels per millimetre, blurred by its focus
  and given its sensor noise, then read with the live pipeline.
  `QrCardPhone.good`, `fair` and `poor` are 14, 8 and 5 pixels per
  millimetre with a focus spread of 0.03, 0.08 and 0.15 mm and noise of
  2, 6 and 12 grey levels.

## Verification

- The simulated phones, seed 1, read these cells (Y read, . missed,
  columns 1 to 8):

| Phone | Size | Contrast | Blur | Shapes | Limits |
|---|---|---|---|---|---|
| good | YYYYYYYY | YYYYYYYY | YYYYYYY. | YYYYYYYY | 0.15 mm, 8%, 0.27 mm, 8 shapes |
| fair | YYYYYYY. | YYYYYY.. | YYYYYYY. | YYYYYYY. | 0.18 mm, 18%, 0.27 mm, 7 shapes |
| poor | YYY.Y... | YYYYY... | YYYYYY.. | YYYYYY.. | 0.40 mm, 25%, 0.22 mm, 6 shapes |

  The test checks that each limit moves the right way from the good to
  the poor phone, and the limit rule on a hand-made set of payloads.
- The PDF (536,736 bytes) rendered by Poppler at 600 dpi: quail's reader
  read 31 of the 32 codes from the page, cropped to their boxes; it
  missed the 8% contrast code. The SVG rendered in Chrome shows the same
  page.
- The SVG has 32 code groups and 7 blur filters, the PDF 7 images, and
  the first cell of every row reads back as printed.

## Consequences

- The phone simulation is a model: one camera, one sharp print, no
  paper texture, glare or hand shake. Real phones should be measured
  with the printed card; the simulated limits only show that the card
  ranks phones the right way.
- The limits are only as fine as the steps between cells, and a phone
  that misses one cell and reads the next is limited by the miss.
- Printers change the result: dot gain thickens dark modules and a
  printer's own blur adds to the printed blur, so the card measures
  phone and printer together. Print it on the printer the codes will
  use.
- The shape row includes shapes outside the safe envelope (ADR 0022), on
  purpose; in debug builds the renderer logs a warning for them.
