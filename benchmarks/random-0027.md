# Random looks (ADR 0027)

Recorded 2026-11-21 on an Apple M3 Max with `dart run tool/random_eval.dart`
in `quail` (JIT, about 76 seconds for both runs). For each safety mode,
1000 seeds (seed i * 7919) over five payloads (a short and a long URL, a
Wi-Fi string, plain text and a mailto link), every second one with a logo.
Each look is drawn by the core and read back by the quail reader through
`QrVerifier` (logo modules excavated, no logo image drawn).

| Mode | Inside the envelope with an ok verdict | Read back | Wrong payloads | Mean time per look |
|---|---|---|---|---|
| scannable | 1000 / 1000 | 1000 | 0 | 33.9 ms |
| anything | 61 / 1000 | 805 | 0 | 27.9 ms |

Re-rolls the scannable mode needed (seeds moved past the one asked for):
0 for 681 looks, 1 for 218, 2 for 64, 3 for 30, 4 for 5, 5 for 1 and 7
for 1; the limit is 16. The anything mode never re-rolls.

The time includes encoding, fitting the logo, building the geometry and
running the analyzer and the envelope check for every roll; reading back
is not included.

## Re-run for ADR 0028 (2026-11-24)

Same machine and command (about 65 seconds) after looks with an outline
got 2 modules of outer padding and re-rolls moved to
`QrRandomizer.retrySeed` steps instead of seed + 1:

| Mode | Inside the envelope with an ok verdict | Read back | Wrong payloads | Mean time per look |
|---|---|---|---|---|
| scannable | 1000 / 1000 | 1000 | 0 | 27.7 ms |
| anything | 61 / 1000 | 804 | 0 | 22.6 ms |

Re-rolls in the scannable mode: 0 for 683 looks, 1 for 210, 2 for 71, 3
for 24, 4 for 7, 5 for 3 and 6 for 2.

## Re-run for ADR 0029 (2026-12-04)

Same machine and command (about 1 minute 46 seconds) after random looks
started drawing a pattern half the time; details in `patterns-0029.md`:

| Mode | Inside the envelope with an ok verdict | Read back | Wrong payloads | Mean time per look |
|---|---|---|---|---|
| scannable | 1000 / 1000 | 1000 | 0 | 41.4 ms |
| anything | 34 / 1000 | 789 | 0 | 31.8 ms |

Re-rolls in the scannable mode: 0 for 737 looks, 1 for 193, 2 for 52, 3
for 10, 4 for 7 and 5 for 1.
