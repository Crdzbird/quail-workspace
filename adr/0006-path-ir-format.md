# ADR 0006: Path IR binary format and geometry determinism

Status: Accepted (2026-11-19)

## Context

The C++ core builds the vector geometry of a styled code; Flutter paints it
with one cached `ui.Path` per layer, and the SVG and PDF exporters write it.
The geometry must be byte-identical on every platform (R2), cheap to read
from Dart without copying (section 4), and stable enough to version.

## Decision

Coordinates:

- All geometry uses signed 32-bit integers in fixed point with 1024 units
  per module. Coordinates start at the top-left corner of the quiet zone.
- Circles and rounded corners are cubic Bezier curves. The control offset for
  radius `r` is `(r * 36195 + 32768) >> 16` (kappa 0.552292, error below
  0.00001 of the radius). No floating point is used to build geometry.
- Every layer is filled with the even-odd rule. Shapes inside a layer never
  overlap, so even-odd gives rings and holes without orientation rules.

Binary layout, little-endian, every section 4-byte aligned:

| Offset | Type | Field |
|---|---|---|
| 0 | u8[4] | magic `QPIR` |
| 4 | u16 | format version, 1 |
| 6 | u16 | flags (bit 0: even-odd fill, always set) |
| 8 | i32 | units per module (1024) |
| 12 | i32 | width in units |
| 16 | i32 | height in units |
| 20 | u32 | layer count |
| 24 | u32 | total size in bytes |
| 28 | u32 | reserved, 0 |

Then one 32-byte entry per layer: `u16 role`, `u16 reserved`,
`u32 subpath count`, `u32 verb count`, `u32 point count`,
`u32 groups offset`, `u32 verbs offset`, `u32 points offset`,
`u32 reserved`. Offsets are from the start of the buffer.

- `groups`: one u16 group id per subpath (for example the finder index 0 top
  left, 1 top right, 2 bottom left), padded to 4 bytes.
- `verbs`: one u8 per verb, padded to 4 bytes: 0 move (1 point), 1 line
  (1 point), 2 quad (2 points), 3 cubic (3 points), 4 close (0 points).
- `points`: i32 x, i32 y pairs.

Layer roles: 0 data (data, format, version and dark module), 1 timing,
2 finder frame, 3 finder ball, 4 alignment frame, 5 alignment ball,
6 decoration. Empty layers are omitted.

Versioning: a reader rejects an unknown major format version. New fields go
into reserved slots or new layer roles; any change to existing semantics
bumps the format version and the C ABI minor version.

## Consequences

- Dart reads points with `asTypedList` on little-endian hosts (every
  supported target) and builds one `ui.Path` per layer.
- SVG path data and PDF content streams print integers only, so exports are
  locale independent and byte-identical everywhere.
- 1024 units per module limits a symbol plus quiet zone and decoration to
  about two million modules per side, far above version 40.
