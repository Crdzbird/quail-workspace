# ADR 0084: Shared-secret codes

Status: Accepted (2026-12-26)

## Context

Feature 51 of the roadmap to 1.0, final round: some payloads should
open only when several people agree, such as a safe's combination, a
recovery key or a release code. Splitting the text in pieces leaks a
part of it with every piece. Sealed codes (ADR 0069) hide a payload from
everyone but one key holder; here no single holder, and no group smaller
than a threshold, may learn anything.

## Decision

- In quail_trust, `shareSecret(payload, threshold: k, count: n)` splits
  the UTF-8 payload by Shamir secret sharing over GF(256) (A. Shamir,
  1979), with the AES polynomial 0x11B: for every byte a polynomial of
  degree k - 1 whose constant is the byte and whose other coefficients
  come from `Random.secure`, evaluated at x = 1 to n. Any k values give
  the polynomial back by Lagrange interpolation at x = 0; k - 1 values
  fit every possible byte equally often, so they reveal nothing but the
  length. 2 <= k <= n <= 255, or an `ArgumentError`.
- The shared secret is the payload followed by an 8 byte tag, the start
  of the SHA-256 of `quail-share-v1` and the payload. The tag is split
  with the payload, so it reveals nothing either, and a restored payload
  is trusted only when its tag matches.
- A share is binary: version (1), a random 4 byte split id, k, n, its
  index (x), one value per byte of payload and tag, and a checksum, the
  first 4 bytes of the SHA-256 of everything before it. 20 bytes are
  added to the payload. The text is `QSHARE:` and the bytes in Base45
  (RFC 9285), as sealed codes do, so the whole code is in alphanumeric
  mode.
- `QrShare.parse` reads one share, for an app to show which shares are
  in and how many are needed. `combineShares(scanned)` takes shares in
  any order and with repeats; it skips texts that are not shares, fail
  their checksum, or belong to another split than the first valid share,
  then tries every set of k distinct shares until one restores a payload
  whose tag matches. `QrShareResult` gives the status (`restored`,
  `tooFew`, `mixed`, `damaged`, `malformed`, `tampered`, `notShare`),
  the payload, the distinct shares found and the threshold.

## Verification

- GF(256) multiplication matches the AES examples (0x57 times 0x83 is
  0xC1, 0x53 and 0xCA are inverses), and every product divides back.
- For every n from 2 to 6 and every k from 2 to n, each of the 99 sets of
  k shares restores the payload, in reverse order and with a repeat, and
  every set of k - 1 shares gives `tooFew` and no payload.
- For a 3 of 5 split, every one of the 65,536 value pairs of shares 1
  and 2 fits each of the secrets 0x00, 0x41 and 0xFF exactly once, over
  all 65,536 polynomials. Over 20,000 seeded splits, the high nibbles of
  two shares fill 256 cells evenly: `dart run tool/share_study.dart`
  gives chi-square statistics of 250.5, 281.5 and 244.4 for the three
  secrets (255 degrees of freedom); the test bounds them, and the
  statistic between the secrets 0x00 and 0xFF, between 160 and 360.
- A byte changed in a share fails its checksum (`damaged`); a changed
  value or index with the checksum recomputed restores a payload whose
  tag fails (`tampered`); with one more good share the payload is still
  restored. Shares of two splits give `mixed`; cut texts, version 2, a
  threshold of 1 or above the count, an index of 0 or above the count
  give `malformed`.
- Five shares of a Wi-Fi payload render, read back with quail's reader
  exactly, and three of them, in three different picks, restore it.
- Sizes from the same tool, 3 of 5 at the encoder's defaults (level M,
  raised when it fits): a payload of 16 characters becomes 61 (version 2
  to 3), 48 becomes 109 (4 to 5), 100 becomes 187 (6 to 8), 200 becomes
  337 (10 to 11) and 400 becomes 637 (15 to 16). Splitting 400
  characters and restoring them took 409 microseconds on this Mac.

## Consequences

- With exactly k shares, a forged share is detected but cannot be told
  from the honest ones; with more than k, the search over sets finds an
  honest set. That search tries every set of k, so it grows quickly with
  many shares given at once; give it the shares at hand.
- Anyone holding k shares learns the payload and can compute every
  other share of the split; a holder can also lie about which share they
  hold. There is no proof of who made a split: sign
  the payload first with `QrSigner` when that matters.
- Every share shows the payload's length, the split id, k and n.
- The table lookups in GF(256) are not constant time; on a phone
  splitting its own secret that leaks nothing to a remote attacker, but
  the code is not hardened against local timing attacks.
- Other scanners show `QSHARE:` and Base45; a share alone is useless by
  design.
