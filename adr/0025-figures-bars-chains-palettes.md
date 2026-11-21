# ADR 0025: Codes inside figures, bar and chain modules, palette colours

Status: Accepted (2026-11-20)

## Context

The owner shared examples of styled codes (2026-11-20):

- shaped codes sold as "custom shape QR": a rabbit, a seated figure, a
  golf bag, a state map, each a texture of modules with the code hidden
  inside;
- an Instagram-style code whose modules are horizontal pill bars;
- a "purple-chain" code whose modules join their diagonal neighbours;
- a "newYear" code whose dots take colours from a small palette.

Today (read from the source on 2026-11-20):

- Silhouettes (ADR 0021, 0024) centre the symbol and scale the outline
  until it contains the centred square (plus one module for `symbol` and
  `seamless`). That assumes an outline that is star-shaped around its
  centre (`SilhouetteMargin`); for a rabbit the centre may sit in a thin
  part or even outside the body, so the outline grows huge or the build is
  refused.
- Module shapes (`qr_module_style.shape`): square, rounded, circle,
  diamond, connected and liquid. Connected and liquid join neighbours in
  both directions.
- A layer is filled with one `QrBrush` (solid, gradients, image, shader).
  Path IR subpaths carry a 16-bit group id, used today only for finder
  and alignment indexes.

## Decision

### Codes inside any figure

- `QrSilhouette` gains a placement: `centre` (today, default) or `widest`.
  Under `widest` the core finds the largest axis-aligned square inside the
  outline (on a grid of the unit shape, integer arithmetic) and places the
  symbol there, scaling the outline so that square holds the symbol and
  the ring the fit needs. The outline no longer has to be star-shaped.
- C ABI 0.10: `silhouette_placement` appended to `qr_geometry_options`
  (0 centre, 1 widest; zero-initialised callers keep today's behaviour).
- The analyzer and envelope apply unchanged; the decode corpus gains
  figure outlines (a rabbit, a seated figure, a map-like polygon, a tall
  thin shape) from `silhouetteFromPath`.

### Bar and chain modules

New `ModuleShape` values (appended to `shape`):

- `barsHorizontal`: runs of dark modules in a row become one pill with
  round ends; single modules are dots.
- `barsVertical`: the same down the columns.
- `chain`: each dark module is a dot joined by a capsule to its dark
  diagonal neighbours (and, optionally, orthogonal ones), like the chain
  example. The capsule width is the style's `scale`.

All are built in the C++ core, deterministic and integer-only like the
existing shapes, so goldens, exports and the web share them. Each new
shape is measured with the regression suite and the silhouette corpus;
it enters the safe envelope only at the widths where every code decodes,
and its measured rate is published.

### Palette colours

- The core can tag each data and decoration subpath with a palette slot:
  `palette_size` (0 to 16, 0 off) and a seed, appended to
  `qr_geometry_options`; the slot goes in the subpath's group id, so the
  path IR format does not change.
- `quail_flutter` adds `PaletteBrush(colors)`: the painter splits a layer
  by group and fills each slot with its colour. SVG and PDF exports take a
  palette in `qr_export_options` (appended) and colour by group the same
  way.
- The contrast guard and analyzer use the worst colour of the palette
  against the background, so a pale palette entry is reported.

## Verification

- Goldens for each new shape, a palette code and a figure placed with
  `widest`; existing goldens unchanged.
- Regression suite runs for bars and chains at several widths; figure
  outlines in the silhouette corpus under `seamless`; decode rates in a
  benchmark; any wrong payload fails.
- Gallery pages showing the owner's example looks: Instagram-style bars
  with a centre logo on a gradient, a chain code, a palette dot code and
  figure-shaped seamless codes.

## Consequences

- C ABI 0.10 (fields appended, shapes appended); older callers are
  unaffected.
- Three more module shapes for the analyzer to judge; chains in particular
  may fall outside the envelope at some widths, which is reported rather
  than hidden.
- A palette is a per-subpath colour, not a per-pixel one; gradients
  across a palette stay out of scope.

## Owner decisions (2026-11-20)

- Approved as written.
- Custom outlines made with `silhouetteFromPath` default to `widest`;
  built-in outlines stay centred.
- Chain links are diagonal by default, with an option to also join row
  and column neighbours.

## Implementation notes (2026-11-20)

Delivered in two parts: figures, bars and chains first; palette colours
next, in their own change.

- Placement: the outline is sampled on a 128 by 128 grid; a cell counts
  when its four corners are inside. The largest square of such cells
  (ties go to the one nearest the centre) is found by dynamic programming,
  then the smallest canvas is searched whose outline holds the symbol and
  the fit's ring, centred in that square, checked exactly along its
  perimeter. Centred placement gives byte-identical geometry to before.
- Path IR: the header flags get bit 1 (value 2) for a placed symbol, whose
  top-left module is stored in the reserved `u16` slots at offsets 28 and
  30; the layer entry's reserved `u16` at +2 holds layer flags, bit 0 for
  the non-zero fill rule. The format version is unchanged (ADR 0006
  reserved these slots).
- Bars are one rounded rectangle per run (corner radius at most half the
  scale). Chains are a dot per module plus a link rectangle per joined
  neighbour; links and dots overlap, so chain layers fill with the
  non-zero rule in the rasterizer, SVG, PDF and Flutter.
- `ModuleShape.chain` joins diagonal neighbours; `chainFull` also joins
  row and column neighbours (the owner's optional orthogonal links).
- Envelope bounds from the measurements in `benchmarks/figures-0025.md`:
  bars at a scale of 0.5 or more; chains from 0.6 to 0.8, the widths
  where every measured code decodes.
- `silhouetteFromPath` unions every contour before sampling, so a figure
  made of overlapping parts becomes one outline.

## Implementation notes, palette colours (2026-11-21)

- C ABI 0.12: `palette_size` (0 off, 1 to 16) and `palette_seed` appended
  to `qr_geometry_options`; `palette` and `palette_length` (0 to 16) to
  `qr_export_options`.
- The slot of each data and decoration subpath (modules, merged runs,
  ring dashes) is a hash of the seed and the subpath's first point, so a
  module keeps its colour when other modules change. It is stored in the
  subpath's group id; layers that carry slots set path IR layer flag bit
  1. The format version is unchanged.
- Slots do not change the shapes: the rasterizer output with and without
  a palette is identical (native test), so decode rates are those of the
  same style without a palette. The risk a palette adds is contrast,
  which the guard and the analyzer judge with the palette's worst colour.
- SVG and PDF write one path per colour; the decoration edge's slots stay
  inside the outline clip. Flutter's `PaletteBrush` paints a palette
  layer slot by slot; layers without slots, and motion effects, use its
  first colour.

