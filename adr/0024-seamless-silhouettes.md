# ADR 0024: Seamless silhouettes

Status: Accepted (2026-11-20)

## Context

The owner wants a heart or circle QR code whose modules form the shape,
not a square code on a heart-shaped background (2026-11-20, after seeing
the Outlines page of ADR 0021).

A QR symbol is always a square matrix (ISO/IEC 18004), so the readable
data cannot itself be heart-shaped. Shaped codes elsewhere are a square
symbol surrounded by decoration modules drawn like the data, packed until
the square is no longer visible.

Today (ADR 0021): decoration fills a seeded half of the cells inside the
outline, never within the quiet zone. `SilhouetteFit.symbol` keeps one
module of light margin around the whole symbol (measured: without it, up
to 9 of 12 codes per outline failed on a dark page). That light square
ring is what makes the code look square inside the shape.

Finder patterns carry a light separator only on their inner sides; a
reader finds them by the 1:1:3:1:1 ratio on lines that run out of the
symbol, so the outer sides need light around them.

## Decision

- New opt-in fit `SilhouetteFit.seamless` (C ABI: `silhouette_fit` 2,
  appended value, no struct change, ABI 0.9). Defaults stay as they are.
- Under `seamless` decoration cells may sit directly next to the symbol,
  so the outline hugs the bare symbol and the modules run on without a
  ring.
- Finder guard: decoration never takes a cell that touches the outer
  edge of a finder pattern; each of the three finders keeps a one-module
  light L outside it, which reads as part of the eye. Measured with and
  without the guard; the guard is kept only if it is needed.
- Decoration is drawn like data by default (the same layer brush unless
  the app sets one for `LayerRole.decoration`), at the same seeded
  density as today.
- `QrStyle.quietZone` has no effect between symbol and decoration under
  `seamless`; `outerPadding` still sets the space outside the outline.

## Verification

- The silhouette corpus of ADR 0021 (every built-in, the presets, seeded
  random outlines) under `seamless`, with and without the finder guard,
  on light and dark pages, clean and with the simulated capture of ADR
  0022, read by zxing-cpp v3.1.1 and the quail reader without the second
  chance. Any wrong payload fails; decode rates go to
  `benchmarks/silhouettes-0024.md`.
- The analyzer (ADR 0022) reports the measured quiet zone; `seamless` is
  inside the safe envelope only if the corpus shows every code decoding,
  otherwise it is documented as outside with its measured rate and debug
  builds warn.
- Goldens for a seamless heart and circle; existing goldens unchanged.

## Consequences

- One more fit value and a guard rule in the builder; square codes and
  the other fits are byte-identical to before.
- Seamless codes may scan less reliably than the default fits; the
  measured rates are published, not hidden.

## Measured refinements (2026-11-20)

- The finder guard is needed: without it 69 of 336 images read with
  zxing-cpp; with it 335 of 336 (the one miss is the square baseline, which
  is not seamless, and it reads with the second chance). No wrong payload
  in either case. The guard is always on; `SilhouetteSpec.finder_guard`
  stays in the C++ core for the measurement tool only and is not part of
  the C ABI.
- The outline must contain the symbol and one module around it, not the
  bare symbol: otherwise the guard cells can fall outside the background
  and show the page (dark pages read 137 of 168). Decoration still runs up
  to the symbol in that ring, except on the guard cells.
- Every seamless code decodes, so `seamless` is inside the safe envelope;
  its quiet zone option is ignored and no longer checked against the
  envelope's 2 modules.
- The analyzer's quiet zone check (ADR 0022) now measures the light margin
  around the three finder patterns instead of the whole symbol, which is
  what the readers need. For codes without seamless decoration the value
  is the same: 395 of 400 suite codes measure exactly as before; the other
  five are custom polygon outlines that clip the margin away from the
  finders and now measure higher. The calibrated thresholds stay.
- Smooth edges for any outline (owner review, 2026-11-20): under
  `seamless` a decoration cell is drawn when its centre is inside the
  outline, and all seamless decoration goes to a new path IR layer role,
  `decorationEdge` (8), which every renderer clips to the outline: the
  core rasterizer, the SVG export (a `clipPath` with a content-derived id)
  and the PDF export (`W n`), and Flutter painting. The owner compared a
  plain edge, a lighter fill and a border and chose the plain edge with an
  even texture. Other fits draw no edge layer, so their output is
  unchanged; readers that do not know role 8 skip it.
- Native goldens gain two rows (a seamless heart and circle); every other
  row is unchanged.
- Numbers: [benchmarks/silhouettes-0024.md](../benchmarks/silhouettes-0024.md).

## Owner decisions (2026-11-20)

- Approved as written: the seamless look, opt-in, with the finder guard
  kept only if the measurements need it.
