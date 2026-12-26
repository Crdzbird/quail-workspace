# ADR 0055: Rotating ticket codes

Status: Accepted (2026-12-26)

## Context

Feature 22 of the roadmap to 1.0: a ticket or a pass shown on a phone can
be screenshotted and shared. A signature (ADR 0054) does not help: the
copy is genuine. A code that changes every few seconds makes the copy
stale almost at once.

## Decision

- `QrRotatingCode(secret, period:)` in quail_trust works like one-time
  password apps: windows are whole multiples of `period` (10 seconds by
  default) since the Unix epoch, and `payloadAt(payload, time)` appends
  `qr1.<window>.<tag>`, as a `#` fragment for a web link without one and
  as a last line otherwise. The tag is the first 12 bytes of
  HMAC-SHA256, keyed with the shared secret, of `quail-rot-v1`, the window
  and the payload, in 16 base64url characters.
- `verify(scanned, now:, skew:)` returns the payload without its tag and
  `current` (within `skew` windows, one by default, of now), `expired`,
  `forged` (the tag does not match) or `notRotating`.
- `QuailRotatingCode(payloadAt:, period:)` in quail_flutter keeps one timer
  set for the next window boundary, asks for the new payload on time and
  draws it as a `QuailCode` that morphs between payloads, or with a
  builder. quail_flutter stays free of crypto: the payload source is a
  function.

## Verification

The tests check HMAC-SHA256 against RFC 4231 test 2, that codes change
each window, that one window of skew is accepted and older codes expire,
that a changed payload or another secret is forged, and that the widget
changes its payload exactly at each window boundary.

## Consequences

- Issuer and checker share a secret, so the checker must be trusted, as
  with door readers. A signed rotating code would allow public checking
  at the cost of a much longer payload; apps can combine the two.
- The phone's clock must be roughly right; one window of skew either side
  is allowed by default.
