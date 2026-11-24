# Ring decoration (ADR 0026)

Recorded 2026-11-21 on an Apple M3 Max with a Release build of
`native_test/tools/rings_eval` (about 39 seconds). Every outline of the
silhouette catalog (built-ins, presets, both fits, outer padding and
three seeded random outlines) and the four figures of ADR 0025 at their
widest spot, with ring decoration at bands 0 and 4. Dash widths follow
the data style: horizontal bars at 0.5 and 0.6, dots at 0.85 and squares
at 1.0. Each code is drawn on a light and a dark page under four
conditions (clean, box blur 1, noise 60, perspective) at 4 pixels per
module; payloads and levels rotate through the corpus payloads at M, Q
and H. "quail" is the quail reader without the second chance.

Ring decoration (ADR 0026), wrong payloads: 0

| Page / band | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| dark / band 0 | 288 | 288 | 288 | 288 |
| dark / band 4 | 288 | 288 | 288 | 288 |
| light / band 0 | 288 | 288 | 288 | 288 |
| light / band 4 | 288 | 288 | 288 | 288 |

| Dash width / band | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| bars 0.5 / band 0 | 144 | 144 | 144 | 144 |
| bars 0.5 / band 4 | 144 | 144 | 144 | 144 |
| bars 0.6 / band 0 | 144 | 144 | 144 | 144 |
| bars 0.6 / band 4 | 144 | 144 | 144 | 144 |
| dots 0.85 / band 0 | 144 | 144 | 144 | 144 |
| dots 0.85 / band 4 | 144 | 144 | 144 | 144 |
| squares 1.0 / band 0 | 144 | 144 | 144 | 144 |
| squares 1.0 / band 4 | 144 | 144 | 144 | 144 |

| Outline | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| figure-bottle | 64 | 64 | 64 | 64 |
| figure-person | 64 | 64 | 64 | 64 |
| figure-rabbit | 64 | 64 | 64 | 64 |
| figure-state | 64 | 64 | 64 | 64 |
| outline-circle | 64 | 64 | 64 | 64 |
| outline-circle-padding-2 | 64 | 64 | 64 | 64 |
| outline-circle-quiet-zone | 64 | 64 | 64 | 64 |
| outline-heart | 64 | 64 | 64 | 64 |
| outline-hexagon | 64 | 64 | 64 | 64 |
| outline-random-1 | 64 | 64 | 64 | 64 |
| outline-random-2 | 64 | 64 | 64 | 64 |
| outline-random-3 | 64 | 64 | 64 | 64 |
| outline-rounded-square | 64 | 64 | 64 | 64 |
| outline-shield | 64 | 64 | 64 | 64 |
| outline-speech-bubble | 64 | 64 | 64 | 64 |
| outline-squircle-4 | 64 | 64 | 64 | 64 |
| outline-squircle-8 | 64 | 64 | 64 | 64 |
| outline-star | 64 | 64 | 64 | 64 |

Every image decodes with both readers, so ring decoration is inside the
safe envelope with any outline, fit and band.

## Re-run for ADR 0028 (2026-11-24)

Same machine and command after ring dashes were made to end where their
round ends meet the outline and the polygon outline test was made exact
on large canvases: every table above came out identical (1152 of 1152
images decode with each reader, 0 wrong payloads), in about 42 seconds.
