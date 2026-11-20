# Seamless silhouettes (ADR 0024)

Recorded 2026-11-20 on an Apple M3 Max with `native_test/tools/seamless_eval`
(Release). Every outline of the silhouette catalog (built-ins, presets and
three seeded random outlines) under `SilhouetteFit.seamless`, with square,
dot (0.85) and liquid modules, on a light and a dark page, under four
conditions (clean, box blur 1, noise 60, perspective), at 4 pixels per
module. Payloads and levels rotate through the corpus payloads at M, Q and
H. "quail" is the quail reader without the second chance.

The outline contains the symbol and one module around it, and decoration
runs up to the symbol except for the finder guard: an L of light cells
outside each finder pattern. A first version fitted the outline to the
bare symbol; the guard cells could then fall outside the background and
dark pages read 137 of 168, rounded squares and speech bubbles 15 of 24.

`square-padding-2` is a square code with outer padding, not seamless (a
square has no decoration); it is listed as the baseline.

Seamless silhouettes (ADR 0024), wrong payloads: 0

| Finder guard / page | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| guard / dark | 168 | 168 | 168 | 168 |
| guard / light | 167 | 167 | 168 | 168 |
| no guard / dark | 35 | 35 | 36 | 168 |
| no guard / light | 34 | 34 | 35 | 168 |

| Module style / guard | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| dots / guard | 112 | 112 | 112 | 112 |
| dots / no guard | 39 | 39 | 40 | 112 |
| liquid / guard | 112 | 112 | 112 | 112 |
| liquid / no guard | 16 | 16 | 17 | 112 |
| squares / guard | 111 | 111 | 112 | 112 |
| squares / no guard | 14 | 14 | 14 | 112 |

| Outline / guard | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| outline-circle / guard | 24 | 24 | 24 | 24 |
| outline-circle / no guard | 2 | 2 | 2 | 24 |
| outline-circle-padding-2 / guard | 24 | 24 | 24 | 24 |
| outline-circle-padding-2 / no guard | 6 | 6 | 6 | 24 |
| outline-heart / guard | 24 | 24 | 24 | 24 |
| outline-heart / no guard | 6 | 6 | 6 | 24 |
| outline-hexagon / guard | 24 | 24 | 24 | 24 |
| outline-hexagon / no guard | 2 | 2 | 2 | 24 |
| outline-random-1 / guard | 24 | 24 | 24 | 24 |
| outline-random-1 / no guard | 0 | 0 | 0 | 24 |
| outline-random-2 / guard | 24 | 24 | 24 | 24 |
| outline-random-2 / no guard | 3 | 3 | 3 | 24 |
| outline-random-3 / guard | 24 | 24 | 24 | 24 |
| outline-random-3 / no guard | 0 | 0 | 0 | 24 |
| outline-rounded-square / guard | 24 | 24 | 24 | 24 |
| outline-rounded-square / no guard | 12 | 12 | 12 | 24 |
| outline-shield / guard | 24 | 24 | 24 | 24 |
| outline-shield / no guard | 1 | 1 | 1 | 24 |
| outline-speech-bubble / guard | 24 | 24 | 24 | 24 |
| outline-speech-bubble / no guard | 8 | 8 | 8 | 24 |
| outline-square-padding-2 / guard | 23 | 23 | 24 | 24 |
| outline-square-padding-2 / no guard | 23 | 23 | 24 | 24 |
| outline-squircle-4 / guard | 24 | 24 | 24 | 24 |
| outline-squircle-4 / no guard | 3 | 3 | 4 | 24 |
| outline-squircle-8 / guard | 24 | 24 | 24 | 24 |
| outline-squircle-8 / no guard | 2 | 2 | 2 | 24 |
| outline-star / guard | 24 | 24 | 24 | 24 |
| outline-star / no guard | 1 | 1 | 1 | 24 |
