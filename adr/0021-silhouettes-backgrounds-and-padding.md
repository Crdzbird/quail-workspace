# ADR 0021: Code silhouettes, shaped backgrounds, padding and matching scan windows

Status: Accepted (2026-11-20)

## Context

The owner asked for more code outlines and custom ones, a background that
takes the same shape, a way to reduce the padding, and scanner windows
that can match (2026-11-20, after M8).

Today (read from the source on 2026-11-20):

- `Silhouette` is an enum with `square` and `circle`
  (`quail/lib/src/api/silhouette.dart`, `geometry/style.h`). For
  `circle`, `CircleMargin` in `geometry/builder.cpp` grows the canvas
  until a circle contains the whole symbol and its quiet zone, corners
  included, and `FillDecoration` sets a seeded half of the cells between
  that square and the circle as decoration modules.
- The quiet zone is `QrStyle.quietZone`, 0 to 64 modules (default 4).
  With the circle, the band of decoration is about a fifth of the side on
  each side, because the circle must reach the quiet zone's corners.
- The Flutter background is always a rounded rectangle
  (`QrBackground.cornerRadius`, `scene_painting.dart`); SVG and PDF
  exports also fill a rectangle.
- Scanner windows (ADR 0020) can be any `Path` or an eye shape; the dimmed
  area already follows the window.

## Decision

### Silhouettes

- `Silhouette` becomes a value class `QrSilhouette` with built-ins and a
  custom form. Built-ins: `square` (no decoration, as today), `circle`,
  `roundedSquare(radius)`, `squircle(exponent)` (a superellipse),
  `polygon(sides, rotation)` (hexagon, octagon and so on) and
  `custom(points)`: a closed polygon in unit coordinates, at most 512
  vertices. `quail_flutter` adds `QrSilhouette.fromPath(Path)`, which
  flattens a Flutter path (curves included) into such a polygon.
- C++ stays the single source of geometry: the shape is passed through the
  C ABI (a kind, two parameters and an optional vertex array; ABI 0.7,
  fields appended with `struct_size` as before). A cell becomes decoration
  when its centre lies inside the shape and outside the protected square;
  the same test works for convex and concave outlines.
- The margin is the smallest whole number of modules for which the shape
  contains what it must contain (below), found by testing cells, so every
  shape uses one rule.
- Geometry gains an outline layer (`LayerRole.outline`, path IR minor
  version bump per ADR 0006): the silhouette's exact outline, never
  painted as code. Backgrounds and exports read it, so everything shares
  one outline.

### Padding

- `SilhouetteFit`: `quietZone` (today: the outline contains the symbol and
  its whole quiet zone) or `symbol` (the outline only has to contain the
  symbol; it may cut through the empty corners of the quiet zone). Under
  `symbol` decoration still never enters the quiet zone, so the code keeps
  its margin along every edge while the outline sits much closer. Default
  `symbol` for new code; `quietZone` remains for maximum margin.
- `QrStyle.quietZone` stays 0 to 64; the docs state that values under 4
  are outside ISO/IEC 18004 and that 2 is the lowest the corpus will be
  measured at.
- `QrStyle.outerPadding` (0 to 16 modules, default 0): empty space between
  the outline and the canvas edge, so a shaped background can have
  breathing room or none.

### Backgrounds

- `QrBackground.shape`: `outline` (default; follows the silhouette, so a
  circle code gets a circular background) or `rectangle` (today's
  behaviour with `cornerRadius`). For `QrSilhouette.square` the two are
  the same. Image backgrounds are clipped to the same shape.
- SVG, PDF and PNG exports fill the outline the same way.

### Scanner windows

- `WindowShape.fromOutline(QrGeometry geometry)` scales a generated code's
  outline layer to the window bounds, so a scanner window matches the
  codes an app draws; built-in shapes stay available.
- Window padding: `ScanWindow.extent` already sets how much of the view the
  window takes. `ScanWindow.margin` (view pixels, default 0) grows the
  region that is read beyond the visible outline, so a code touching the
  window's edge still decodes without enlarging the drawn window.

### Verification

- The generated corpus (ADR 0018) gains silhouettes: each built-in and two
  custom outlines (a heart and a star) under both fits and quiet zones of
  4, 2 and 1, decoded with and without the second chance. Any wrong
  payload fails; decode rates are recorded in a benchmark, and a
  combination below the square baseline is reported, not hidden.
- Goldens for every built-in silhouette with a shaped background; the
  existing `silhouette_rounded_background` golden is regenerated and the
  change noted.
- The binary-size addition is measured against ADR 0011 (93 to 95 percent
  of the budget is in use).

## Consequences

- Breaking (pre-1.0): the `Silhouette` enum is replaced by `QrSilhouette`;
  the CHANGELOG gives the mapping. The default circle code gets a smaller
  margin (`SilhouetteFit.symbol`) and a circular background; goldens
  change.
- Concave custom outlines (hearts, stars) are allowed, but their decode
  rate is measured and documented rather than promised.
- One more layer in the path IR; readers that do not know the role skip
  it.

## Measured refinements (2026-11-20)

- `SilhouetteFit.symbol` keeps one module of quiet zone inside the
  outline. Fitting the outline to the bare symbol decoded on a light page
  but lost up to 9 of 12 codes per outline on a dark page; with one module
  every one of 360 images decodes on both (`benchmarks/silhouettes-0021.md`).
  The outline still sits 4 to 18 modules closer than with `quietZone`.
- Decoration modules must lie wholly inside the outline (all four corners),
  not only their centres, so no module crosses the shaped background.
- The export background shape is `0` outline, `1` rectangle in the C ABI,
  so zero-initialised callers get the same default as Dart.
- `QrSilhouette.fromPath` is a top-level `silhouetteFromPath` in
  `quail_flutter`: a Dart extension cannot add a factory to a class of the
  pure Dart package.
- Presets: `QrSilhouette.heart`, `star`, `shield` and `speechBubble` are
  fixed integer outlines shared with the native tests; `polygon(sides)`
  builds regular polygons.

## Owner decisions (2026-11-20)

- Approved as written, scanner parts included.
- Default fit: `SilhouetteFit.symbol` (the outline hugs the symbol).
- Corpus outlines besides the built-ins: heart, star, shield and speech
  bubble, plus seeded random custom polygons, because any custom or
  personalised outline must work, not only the listed ones.
