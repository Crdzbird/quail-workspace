# ADR 0070: Curved and angled codes

Status: Accepted (2026-12-26)

## Context

Feature 37 of the roadmap to 1.0, second wave: a square code printed on a
bottle or a cup looks narrower toward its sides, and one painted on a
floor looks squashed from where people stand. Pre-warping the print, so
that it looks square from where it will be seen, is what sign painters do
with anamorphic lettering.

## Decision

- A `QrWarp` maps between the view, the plane through the code's centre
  that faces the eye, and the print, the surface laid flat, both in
  millimetres: `toPrint` follows a line of sight to the surface,
  `toView` projects a print point back to the eye. Both have closed forms
  and return null where the surface is out of sight.
  - `QrCylinderWarp(diameterMm, distanceMm, turnDegrees)`: a cylinder
    seen square on to its axis from `distanceMm` in front of its nearest
    point; a print point's x is the arc length around the cylinder.
  - `QrAngledWarp(heightMm, distanceMm)`: a floor or a wall, the eye
    `heightMm` from the surface and its foot `distanceMm` from the code's
    centre; a homography, so straight lines stay straight.
- `warpCode(code, warp, widthMm:)` lays out the code `widthMm` wide as
  seen. It traces the merged outlines of `moduleOutlines` (ADR 0057)
  through `toPrint`, with a point every quarter module on a cylinder, so
  edges curve as they must. `prewarp: false` prints the plain square code
  instead, to compare. A dark module out of sight throws an
  `ArgumentError`; on a cylinder the symbol must be narrower than
  `d * sqrt(s / (s + d))` for diameter `d` and distance `s`.
- `QrWarpedCode` gives the outlines in print millimetres, `toSvg()` in the
  style of `outlineSvg` (even-odd fill, millimetre units), `rasterize`
  by sampling `darkAt` two by two per pixel, and `cameraView`: the frame
  a camera at the warp's eye, or at another warp's eye, would see, three
  by three samples a pixel, the code and its quiet zone filling four
  fifths of the frame. Reading that frame with `decodeFrame` checks a
  print before it is made.

## Verification

Measured with `quail/tool/curved_study.dart`, which reads
`https://example.com/bottle` in `cameraView` frames: A is version 2 and a
360 pixel camera (about 8.7 pixels per module), B is version 6 and a 240
pixel camera (about 3.9).

| Cylinder, code 30 mm, seen from 250 mm | A plain | A warped | B plain | B warped |
|---|---|---|---|---|
| 200 and 100 mm | reads | reads | reads | reads |
| 60 mm | reads | reads | fails | reads |
| 50 mm | reads | reads | reads | reads |
| 40 and 35 mm | reads | reads | fails | reads |
| 30 mm | reads | no fit | fails | no fit |
| 25 mm | fails | no fit | fails | no fit |

- On a 60 mm cylinder, codes of 40, 45 and 50 mm read warped in A and B;
  plain they read in A and fail in B. 55 mm does not fit.
- A warped 30 mm code on a 60 mm cylinder, designed for 250 mm, read when
  seen from 80, 100, 150, 400 and 1000 mm in A and B; plain, B failed at
  80 and 1000 mm. Turned about its axis, with the camera still aimed at
  the axis, both read at 5 degrees, at 10 degrees only in A, and neither
  from 15 degrees on; a frame twice as wide at the same resolution gave
  the same result.
- A 300 mm floor code, eye at 1600 mm: plain and warped read in A and B
  down to 20 degrees above the floor; plain failed at 15 degrees and
  below, warped read down to 3 degrees, the lowest tried. The print is
  46 cm long at 60 degrees, 117 cm at 20, 231 cm at 10 and 768 cm at 3.
- A floor code designed for 1600 mm high and 6000 mm away (14.9 degrees)
  read warped from 4500, 8000 and 12000 mm away and from 1000 and 2200
  mm high, and failed from 3000 mm; plain it read only from 3000 and 4500
  mm and from 2200 mm high.

Tests check that `toPrint` and `toView` invert each other, that the
outlines, the raster and `darkAt` agree at every module centre on both
kinds of surface, that the SVG carries one subpath per outline, that a
warped label reads on a 40 mm bottle and a warped floor code at 10
degrees where the plain codes fail under the same view, and the
tolerance of a floor code to a viewer farther and nearer than designed.

## Consequences

- quail's reader already reads plain codes on mild curves; pre-warping
  pays on narrow bottles, at low resolution and at low angles. A warped
  print still cannot be wider than the part of the cylinder in sight.
- A warped code is square only from its design point. Bottles turned
  more than about 10 degrees failed whether warped or not, and floor
  codes for low angles grow long and fail when the viewer stands much
  nearer than designed.
- The camera is a model: a pinhole, no lens blur, no glare from a curved
  or glossy surface, and a light background. A phone at the real spot
  stays the final test.
