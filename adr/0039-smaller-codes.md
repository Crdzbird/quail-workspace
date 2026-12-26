# ADR 0039: Smaller codes

Status: Accepted (2026-12-26)

## Context

Feature 6 of the roadmap to 1.0: the encoder already picks the cheapest
segment modes for the text it gets, but the text itself is often written
more expensively than it needs to be. QR's alphanumeric mode takes 5.5 bits
a character against 8 for bytes, but only for capitals, digits and a few
symbols. Fewer modules leave more room for style, logos and labels.

## Decision

- `QrPayloadOptimizer(options:, caseInsensitivePath:).optimize(text)`
  returns a `QrPayloadSuggestion`: the payload to encode, the changes in
  words, both codes, and whether the code got smaller.
- Rewrites keep the meaning: URL scheme and host in capitals (both ignore
  case), default ports and a lone root slash dropped, `tel:` numbers as
  digits, and a vCard written as a MeCard only when every field parses
  back the same. Paths and queries keep their case unless the app says they
  ignore it.
- Each rewrite is kept only when the real encoder does not need a larger
  version for it. When the saving is too small to drop a version, the
  suggestion names the strongest error correction level the new payload
  fits at the same version.

## Consequences

- `https://example.com/` at level M goes from version 2 (25 modules a
  side) to version 1 (21).
- The optimizer never changes what a scanner opens, but a URL in capitals
  looks different when shown as text; apps decide whether to use it.
