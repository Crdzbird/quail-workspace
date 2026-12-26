# ADR 0047: Damage map

Status: Accepted (2026-12-26)

## Context

Feature 14 of the roadmap to 1.0: people put artwork on codes, print them
where they wear, and ask where damage hurts least. Error correction is not
spread evenly: a code reads only while every block keeps enough intact
codewords, and the finder patterns must survive for a scanner to find the
code at all.

## Decision

- `QrDamageMap.of(code)` gives every module a weight from 0 to 1. Function
  modules weigh by role: finders and their separators 1; timing and
  alignment 0.7; format 0.6 and version 0.5, which have two copies; the dark
  module 0.3. A data module weighs one over the number of codewords its
  block can correct, so losing it uses that share of the block's margin.
  Remainder bits weigh 0.
- Block membership comes from the core's codeword index per module
  (`qr_roles`) and the interleaving of ISO/IEC 18004:2015 7.6; capacity is
  half the block's correction codewords less the misdecode protection of
  versions 1 to 3 (Table 9). A test checks that every block owns exactly
  eight modules per data and correction codeword in five symbols.
- `scratchTest(code, text)` renders the code and adds random dark and light
  blots, 1.5 modules in radius by default, until it stops reading, and
  reports the share of modules covered at the last good read of each trial.
  `spareFinders` keeps blots off the finders, to measure error correction
  alone. Seeded and deterministic.

## Measurements

Version 5, `https://example.com/ticket/0042`, 20 trials, mean share of
modules covered at the last good read:

| Level | Finders spared | Anywhere |
|---|---|---|
| L | 3.6% | 3.1% |
| M | 6.0% | 3.9% |
| Q | 8.7% | 3.5% |
| H | 10.3% | 4.2% |

Anywhere, some trials fail on the first blot, when it lands on a finder;
that is why finders weigh most.

## Consequences

- The weights describe the plain symbol; styled renderings can be tested
  with `scratchTest`'s `renderer`.
- Feature 20, smart placement, builds on `QrDamageMap.meanIn`.
