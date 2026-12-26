# ADR 0081: Colour-in codes

Status: Accepted (2026-12-26)

## Context

Feature 48 of the roadmap to 1.0, final round: a colouring page that
turns into a working code once a person colours the marked cells, for
classrooms, activity books and events. Hand colouring is imprecise, so
the person also needs to know, from a photo, whether the page reads and
which cells to fix. Print grading (ADR 0062) already samples module
centres through a symbol's corners, and the scan doctor (ADR 0072)
already finds symbols that do not decode and explains bad photos.

## Decision

- `QrColorInPage(code: ...)` is the page: a light grid over the symbol, a
  small grey dot in each cell to colour, a blank border (`quietZone`, 4
  cells) and, with `prefillFinders` (on by default), the dark modules of
  the three finder patterns printed solid, so a scanner can find the
  page before it is finished. `marked` and `prefilled` say what each
  cell is; `toColor` counts the cells to colour.
- `colorInSvg` writes the page in millimetres (8 mm a cell by default)
  and `colorInRaster` draws it as a `QrRaster`: grid lines at 200 of 255,
  dots at 190 a fifth of a cell across, both light enough to read as
  paper.
- `checkColoring(photo, page)` returns a `QrColoringCheck`:
  - it reads the photo with the still image pipeline, and finds the
    symbol either from that read or with the scan doctor's search, which
    keeps symbols found but not decoded;
  - when the symbol's version matches the page, it samples every cell
    centre with print grading's sampling, now shared as `moduleSamples`
    (`gradePrint` uses the same function), and splits the samples by
    two-means, halfway between the mean colour and the mean paper:
    crayon is lighter than printed ink, so the halfway point between
    paper and the printed finders would call crayon light;
  - `missed` lists marked cells that look light, `stray` light cells that
    look coloured, row by row, as (column, row) of the symbol; `reads`
    and `text` say whether the page decodes, and `done` means it reads
    with no wrong cell;
  - when the symbol is not found, or the page does not read although no
    cell is wrong, `diagnosis` carries the scan doctor's findings about
    the photo.

## Verification

Tests colour `https://example.com/colour-in` (version 3, 29 modules,
334 cells to colour and 99 printed) by simulation at 10 pixels a cell:
each fill is a rectangle covering a set share of the cell at a random
place, stretched past each edge by up to a set share of a cell, in an
uneven crayon grey (40 to 89 of 255) that leaves about one pixel in ten
uncoloured, then blurred by one pixel. A sweep over 10 seeds each, run
on this Mac on 2026-12-26 (VM):

| Fill covers | Past the edges | Reads | Checker finds no wrong cell |
|---|---|---|---|
| whole cell | none, 0.25 or 0.3 | 10 of 10 | 10 of 10 each |
| whole cell | 0.35 | 10 of 10 | 6 of 10 (8 cells flagged in all) |
| whole cell | 0.4 | 10 of 10 | 0 of 10 (43 cells) |
| half | none to 0.3 | 10 of 10 | 10 of 10 each |
| half | 0.35 / 0.4 | 10 of 10 | 9 / 8 of 10 |
| 0.4 | none / 0.25 | 10 of 10 | 5 / 10 of 10 |
| 0.3 | none | 10 of 10 | 0 of 10 (174 cells) |

With fills covering 0.6 and strokes up to 0.2 past the edges, leaving k
random marked cells uncoloured: the page read 10 of 10 times for k = 5,
10 and 15, 6 for 20, 1 for 25 and 0 for 30, and `missed` named exactly
the skipped cells in every run but one (k = 10, 9 of 10).

The tests check, on the VM and in Chrome with dart2js and dart2wasm:
neat fills, half-covered cells, strokes 0.3 past the edges and both at
once read with no wrong cell for three seeds each; 5 missed cells read
and are named exactly; 30 missed and 10 stray cells stop the read and
are named exactly; a blank page is found and lists all 334 cells; a
blank page without printed finders is not found, and the doctor says so.
The print grading tests pass unchanged on the shared sampling.

## Consequences

- The checker judges each cell at its centre, a sixth of a cell across,
  as a scanner samples it. A cell coloured only at its edges counts as
  missed even when error correction still lets the page read, so the
  checker is stricter than the reader; strokes reaching more than about
  a third of a cell into a light neighbour flag it as stray.
- Hand colouring here is simulated: flat rectangles, uniform crayon,
  even light. Real crayon and marker strokes, shadows on the page and
  curled paper were not tried.
- Without printed finders a blank or barely started page cannot be
  located, so the checker can only report that no code was found.
- A light colour (yellow, pale pencil) may not contrast enough with the
  paper for any scanner; the page should say to use a dark colour.
