# Figures, bars and chains (ADR 0025)

Recorded 2026-11-20 on an Apple M3 Max with Release builds of
`native_test/tools/seamless_eval` and `native_test/tools/linked_eval`.

## Codes inside figures

Five outlines from `native_test/support/outlines.cpp`: a rabbit, a
person, a bottle, a map-like state polygon and the heart preset. One code
(corpus payload 0, level Q). "centred canvas" is the canvas side in
modules with the code centred (the behaviour before ADR 0025), "widest
canvas" with the code at the widest spot, both under
`SilhouetteFit.seamless`; "code share" is the symbol side over the widest
canvas side. The state polygon's centre is outside the figure, so the
centred build is refused.

| Figure | centred canvas | widest canvas | code share |
|---|---|---|---|
| rabbit | 149 | 69 | 47% |
| person | 89 | 73 | 45% |
| bottle | 89 | 74 | 44% |
| state | refused | 90 | 36% |
| heart | 89 | 83 | 39% |


Each figure placed at its widest spot is then drawn under the symbol and
seamless fits with square, dot (0.85) and liquid modules, on a light and a
dark page, under four conditions (clean, box blur 1, noise 60,
perspective), at 4 pixels per module. "quail" is the quail reader without
the second chance.

Figure codes at the widest spot, wrong payloads: 0

| Figure / fit | zxing-cpp | quail | quail + second chance | Images |
|---|---|---|---|---|
| bottle / seamless | 24 | 24 | 24 | 24 |
| bottle / symbol | 24 | 24 | 24 | 24 |
| heart / seamless | 24 | 24 | 24 | 24 |
| heart / symbol | 24 | 24 | 24 | 24 |
| person / seamless | 24 | 24 | 24 | 24 |
| person / symbol | 24 | 24 | 24 | 24 |
| rabbit / seamless | 24 | 24 | 24 | 24 |
| rabbit / symbol | 24 | 24 | 24 | 24 |
| state / seamless | 24 | 24 | 24 | 24 |
| state / symbol | 24 | 24 | 24 | 24 |

The rest of the seamless suite (ADR 0024 outlines) is unchanged by this
work; its tables are in `benchmarks/silhouettes-0024.md`.

## Bar and chain modules

One payload (corpus payload 0) at versions 2, 5, 10 and 20 and levels M
and H, square eyes, module radius half the scale, at 4 pixels per module,
ink 30 on paper 225, under four conditions (clean, box blur 1, noise 60,
perspective): 32 images per row. A read counts when it returns the
encoded payload. "quail" is the quail reader without the second chance.

| Shape | scale (tenths) | zxing-cpp | quail | images |
|---|---|---|---|---|
| bars horizontal | 4 | 16 | 16 | 32 |
| bars horizontal | 5 | 32 | 32 | 32 |
| bars horizontal | 6 | 32 | 32 | 32 |
| bars horizontal | 7 | 32 | 32 | 32 |
| bars horizontal | 8 | 32 | 32 | 32 |
| bars horizontal | 9 | 32 | 32 | 32 |
| bars horizontal | 10 | 32 | 32 | 32 |
| bars vertical | 4 | 16 | 16 | 32 |
| bars vertical | 5 | 32 | 32 | 32 |
| bars vertical | 6 | 32 | 32 | 32 |
| bars vertical | 7 | 32 | 32 | 32 |
| bars vertical | 8 | 32 | 32 | 32 |
| bars vertical | 9 | 32 | 32 | 32 |
| bars vertical | 10 | 32 | 32 | 32 |
| chain | 4 | 16 | 16 | 32 |
| chain | 5 | 24 | 24 | 32 |
| chain | 6 | 32 | 32 | 32 |
| chain | 7 | 32 | 32 | 32 |
| chain | 8 | 32 | 32 | 32 |
| chain | 9 | 24 | 24 | 32 |
| chain | 10 | 16 | 16 | 32 |
| chain full | 4 | 21 | 21 | 32 |
| chain full | 5 | 31 | 31 | 32 |
| chain full | 6 | 32 | 32 | 32 |
| chain full | 7 | 32 | 32 | 32 |
| chain full | 8 | 32 | 32 | 32 |
| chain full | 9 | 26 | 26 | 32 |
| chain full | 10 | 18 | 18 | 32 |

The safe envelope takes bars at a scale of 0.5 or more and chains from 0.6
to 0.8, the widths where every image above decodes with both readers.
