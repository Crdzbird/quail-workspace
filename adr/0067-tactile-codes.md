# ADR 0067: Tactile codes

Status: Accepted (2026-12-26)

## Context

Feature 34 of the roadmap to 1.0, second wave: a blind person cannot see
where a code is on a sign, a menu or a door, nor what it leads to before
scanning it. The maker exports of ADR 0057 already print a raised code;
a braille label under it and a mark to find it make the code usable by
touch.

## Decision

- `brailleCells(text)` writes Grade 1 (uncontracted) braille, one 6-bit
  cell per character, bit `d - 1` for dot `d`, so a cell plus 0x2800 is
  its Unicode braille character. Letters fold to lower case (capitals are
  not marked); a run of digits starts with the number sign (dots 3456)
  and uses the letters a to j; a letter a to j right after a digit gets
  the grade 1 indicator (dots 56), as Unified English Braille asks; a
  space is an empty cell and ends the number. Other characters throw.
- `tactileMesh(code, label)` and `tactileStl(code, label)` build one
  closed solid: the raised code of `codeMesh` on top, and below it the
  label in braille after an orientation mark, a raised bar as tall as a
  braille cell at the label's left end, so a finger finds where the
  label starts and which way is up. The mark is quail's own design, not
  a standard. The plate widens, with the code centred, when the label
  is wider than the code.
- Braille sizes (`BrailleSize`) follow Table 703.3.1 of the 2010 ADA
  Standards for Accessible Design, read from the U.S. Access Board's
  copy (access-board.gov/ada, chapter 7) on 2026-12-26:

  | Measure | Table 703.3.1 | quail |
  |---|---|---|
  | Dot base diameter | 1.5 to 1.6 mm | 1.56 across corners, 1.53 across flats |
  | Dot centres in a cell | 2.3 to 2.5 mm | 2.4 mm |
  | Matching dots of neighbouring cells | 6.1 to 7.6 mm | 6.6 mm |
  | Dot height | 0.6 to 0.9 mm | 0.75 mm |

  Section 703.3.1 asks for domed or rounded dots: each dot is a
  spherical cap built of 4 stacked rings of 16 sides with a point on top.
  Section 703.3.2 asks for 9.5 mm from braille to any other tactile
  element; quail keeps 9.5 mm between dot edges and both the mark and the
  nearest raised module of the code.
- The mesh is three parts with shared edges: a grid of cells for the
  label (flat, raised for the mark, or holding a dot, whose flat part
  fans from each corner to a quarter of the dot's base), a flat strip
  whose edges have every corner of both grids above and below it, and
  the code's grid. Walls drop to each lower neighbour, so every edge
  meets a face running the other way.

## Verification

Measured by the tests on 2026-12-26:

- Every letter matches the standard dot patterns of the braille
  alphabet, and words, numbers and the grade 1 indicator match their
  Unicode braille spellings.
- `https://example.com/menu` (version 2) with the label `menu 2`: a
  66.0 by 78.28 mm plate of 8832 triangles, 7 cells (the digit needs the
  number sign) and 18 dots. No edge lacks its partner; the 112 edges
  shared by four faces are exactly the two per place where dark modules
  touch only at a corner, as in ADR 0057. The volume, 11709.944 mm3,
  equals plate, raised modules, mark and 18 domes of 0.8725 mm3 each to
  within 1e-6.
- The label `Quail tactile code` (18 cells, 42 dots) widens the plate to
  136.48 mm with 12884 triangles, under the same checks.
- Read back both ways: the top view of the raised faces, drawn at 4
  pixels per module, reads as the payload with quail's reader, and the
  dots found in the mesh, placed from the mark, decode to the label's
  cells. The tests run on the VM and in Chrome with dart2js and
  dart2wasm.

## Consequences

- Section 703.3 asks for contracted (Grade 2) braille on signs; quail
  writes Grade 1, which every braille reader can read but which takes
  more room. Capitals, punctuation and other scripts are not written.
- Unsure: whether 703.3.2's 9.5 mm is measured edge to edge (quail's
  reading) or centre to centre; the dome's exact profile, which the
  standard leaves open; whether a 0.4 mm nozzle prints the 1.5 mm domes
  well. No tactile code was printed or tried by a braille reader here.
- A camera still needs the code in two colours; the raised modules are
  for finding the code by touch, not for scanning a single-colour print.
