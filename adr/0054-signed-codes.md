# ADR 0054: Signed codes

Status: Accepted (2026-12-26)

## Context

Feature 21 of the roadmap to 1.0: QR phishing works by sticking a code over
a real one. A scanner has no way to tell who made a code. A signature
carried in the payload lets an app that knows the maker's public key
prove it, and flag fakes.

## Decision

- A new package, `quail_trust`, pure Dart, on the `cryptography` package
  (2.9) for Ed25519 and SHA-256; quail itself gains no crypto dependency.
- `QrSigner` holds an Ed25519 key from a 32 byte seed (`fromSeed`) or a new
  random one (`generate`). Its key id is the first 6 bytes of the SHA-256
  of the public key, 8 base64url characters.
- The signed message is `quail-sig-v1`, the key id and the payload, each
  on its own line, so a signature cannot be moved to another key or
  scheme version.
- `sign(payload)` appends `qs1.<key id>.<signature>`, the 64 byte
  signature in 86 base64url characters: as a `#` fragment for an http or
  https link without one, which browsers never send to the server, and as
  a last line otherwise. Ordinary scanners still read and open the code.
- `QrTrust({name: publicKey})` verifies a scanned text and returns the
  payload without its signature and one of `verified` (with the signer's
  name), `forged` (a trusted key id with a signature that does not match),
  `unknownSigner` or `unsigned`.

## Verification

The tests check the `cryptography` package against RFC 8032's first
Ed25519 vector (public key and signature), sign and verify links and
text, restore a signer from its seed, and tell a changed payload, a
stranger's key and an unsigned code apart.

## Consequences

- A copy of a signed code is still valid; signatures stop fakes, not
  photocopies. Rotating codes (feature 22) limit replays.
- Signed payloads are about 100 characters longer, so codes grow by a few
  versions.
- Key distribution, rotation and revocation are the app's.
