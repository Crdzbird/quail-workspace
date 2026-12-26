# ADR 0069: Sealed codes

Status: Accepted (2026-12-26)

## Context

Feature 36 of the roadmap to 1.0, second wave: a QR code is public, and
anyone who can see it can read it. A door code on a delivery label, a
staff Wi-Fi password or a voucher meant for one person needs a code that
only that person's phone can open. Signatures (ADR 0054) prove who made a
code; they hide nothing.

## Decision

- In quail_trust, on the `cryptography` package it already uses (2.9):
  `QrRecipient` holds an X25519 key, from a 32 byte seed (`fromSeed`) or
  new (`generate`), and gives its `publicKey` to senders.
  `QrSealer(publicKey).seal(payload)` encrypts to it, as in an ECIES
  sealed box:
  - a new ephemeral X25519 key per payload, and its shared secret with
    the recipient's key;
  - HKDF-SHA256 of that secret, salted with the ephemeral and recipient
    public keys, with the info `quail-seal-v1`, gives 44 bytes: the
    ChaCha20-Poly1305 key and nonce. Each key seals one payload, so the
    nonce is never reused and need not be sent.
- The binary format is version (1), the first 4 bytes of the SHA-256 of
  the recipient's public key, the 32 byte ephemeral public key, the
  ciphertext and the 16 byte tag; the first 37 bytes are authenticated as
  associated data. 53 bytes are added to the UTF-8 payload.
- The text is `QSEAL:` and the bytes in Base45 (RFC 9285): only QR
  alphanumeric characters, so the whole code is encoded at 5.5 bits a
  character, 8.25 bits a byte.
- `QrRecipient.open(scanned)` returns a `QrSealResult`: `opened` with the
  payload, `notForYou` when the key id is another's, `tampered` when the
  tag does not check, `malformed` for bad Base45, a cut header or an
  unknown version, and `notSealed` for anything else.

## Verification

- X25519 matches RFC 7748 section 6.1 (Alice's public key and the shared
  secret), HKDF-SHA256 matches RFC 5869 test 1, and Base45 matches the
  RFC 9285 examples (`AB`, `Hello!!`, `base-45`, `ietf!`) and round trips
  every byte.
- A payload opens for its recipient and for a recipient restored from
  the seed, and sealing it twice gives different codes. Another key gets
  `notForYou`. A flipped bit in the ciphertext, the tag or the ephemeral
  key, and an all-zero ephemeral key, give `tampered`; a changed key id
  gives `notForYou` and a changed version `malformed`. Dropping the last
  two bytes gives `tampered`; cuts to a length Base45 cannot have, or to
  less than a header and a tag, give `malformed`.
- A sealed Wi-Fi code renders, reads back with quail's reader and opens.
  Measured: its 48 character payload becomes 158 characters, version 4
  to 7 at level M; a 15 character payload becomes 108 (version 1 to 5),
  and a 200 character one 386 (version 10 to 12).

## Consequences

- There is no sender authentication: anyone with the public key can seal
  to it. Apps that need to know the sender sign the payload first with
  `QrSigner` and seal the signed text.
- The key id links codes sealed to the same key, though not to a person;
  it lets a phone with several keys pick one and say "not for you"
  without trying to decrypt.
- Sealing does not stop copying: whoever holds the recipient's key opens
  any copy. Rotating codes (ADR 0055) limit replays.
- Other scanners show 6 characters of prefix and Base45; there is no
  fallback link. Key distribution and storage are the app's.
