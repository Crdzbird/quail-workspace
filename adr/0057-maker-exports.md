# ADR 0057: Maker exports

Status: Accepted (2026-12-26)

## Context

Feature 24 of the roadmap to 1.0: people cut codes from vinyl and wood,
embroider them and 3D print them. Those tools want outlines, not filled
squares side by side (a cutter would trace every shared module edge), and
printers want a closed solid.

## Decision

- `moduleOutlines(code)` traces the dark regions of the plain symbol:
  each dark module adds the edges it does not share with a dark
  neighbour, directed clockwise on screen; the edges chain into closed
  loops, outer outlines clockwise and holes counter-clockwise, turning
  right at points where two modules touch only at a corner, so those stay
  separate pieces. Straight runs keep only their ends.
- `outlineSvg` writes the loops in millimetres (`moduleMm`, 2 by default),
  filled even-odd for vinyl and print or, with `cut`, as hairline red
  strokes for laser cutters. `outlineDxf` writes an ASCII DXF of closed
  `POLYLINE` entities in millimetres with y up.
- `codeMesh` and `codeStl` build a plate (`baseMm`) with raised dark
  modules (`raiseMm`): per module a top and a bottom face, and walls where
  the height drops, to a neighbour or at the rim. Every edge meets a face
  running the other way, so the mesh has no holes; `codeStl` writes binary
  STL with unit normals. The quiet zone must be at least one module.
- Maker exports use square modules: styled shapes would need polygon
  unions, and cutters and printers handle squares best.

## Verification

Filling the outlines by the even-odd rule reproduces exactly the dark
modules of a test code, and their signed area equals the dark module
count; the SVG and DXF carry one path or polyline per loop. The mesh has
no boundary edge, and its volume equals plate plus raised modules
exactly.

## Consequences

- Where two dark modules touch only at a corner, the mesh has a vertical
  edge shared by four faces (non-manifold); the test counts exactly those.
  Slicers accept such meshes; a printed corner contact is fragile anyway.
