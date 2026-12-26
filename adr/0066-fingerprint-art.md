# ADR 0066: Fingerprint art

Status: Accepted (2026-12-26)

## Context

Feature 33 of the roadmap to 1.0, second wave: a common fraud is a
sticker with another code pasted over a real one, on a parking meter, a
menu or a payment sign. Every code looks alike, so nobody notices. If a
code's look followed from its payload, a swapped code would look
different from the one people saw yesterday or on the app's screen.

## Decision

- `fingerprintHash(data, salt:)` hashes the UTF-8 bytes of the salt, a
  zero byte and the payload with 32-bit FNV-1a, then the murmur3
  finalizer, so one changed character flips about half the bits.
  Products are split into 16-bit halves, so the hash is the same on the
  VM and on the web. The optional salt lets an app have its own family of
  looks.
- `fingerprintArt(data, salt:)` turns the low 12 bits of the hash into a
  `QuailFingerprint`:
  - 3 bits: the main hue, one of eight named hues (red, orange, olive,
    green, teal, blue, violet, magenta) at saturation 0.75 and lightness
    0.4;
  - 2 bits: the second colour, 2, 3, 5 or 6 hues on, never a neighbour;
  - 3 bits: the module shape, eight of the preset shapes of ADR 0042
    (rounded, dots, liquid, connected, diamonds, bars, columns, chain);
  - 2 bits: the eyes (square; square with round pupils; rounded;
    squircle with round pupils);
  - 2 bits: how the two colours run (across, down, corner to corner, or
    from the centre out).
- Both colours are fixed to 4.5:1 with `fixContrast` (ADR 0040) on a
  ground of white tinted 6% toward the main hue. The look also lists its
  features in words, for captions and for people describing a code.
- There are 12 visually distinct bits, 4096 looks. This is a hint for
  people, not security: a forger who tries a few thousand payloads (a
  changed query string is enough) finds one with the same look. Codes
  that must not be forged should be signed (ADR 0054).

## Verification

Measured by the tests on 2026-12-26:

- The hash matches a plain FNV-1a and murmur3 reference on five vectors,
  one of them with a non-ASCII character; the reference itself gives
  the published FNV-1a values for `a` (0xe40c292c) and `foobar`
  (0xbf9cf968).
- The same payload gives equal style, brushes, ground and features; a
  salt changes the look.
- 1000 payloads that differ in a counter (`.../item/0` to `.../item/999`)
  get 882 different looks, as expected for 4096 equally likely ones; no
  two neighbours share a look, neighbours differ in 4.11 of the 5
  features on average (4.0 expected), and each of the 12 bits is set in
  476 to 534 of the 1000.
- All 4096 looks reach at least 4.5:1 and are inside the safe envelope
  with that contrast.
- 32 looks covering every module shape, eye, palette pair and pattern,
  and the looks of 16 payloads, are rendered to PNG at 360 pixels and
  read back with quail's reader.

## Consequences

- People must look: the feature helps only when they remember a code or
  compare it with the look an app shows them. Two looks can share some
  features, and colour-blind viewers may not tell some hue pairs apart,
  so shapes and eyes carry 5 of the 12 bits.
- The hash and the choices are integer maths, the same on every
  platform; the colours come from Flutter's floating-point colour maths,
  and the tests run on the VM only.
- Changing the tables changes every look, so they are part of the API.
