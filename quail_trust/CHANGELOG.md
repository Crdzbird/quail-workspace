## 1.0.0

- Shared-secret codes: `shareSecret` splits a payload into n codes by
  Shamir secret sharing over GF(256), any k of which restore it with
  `combineShares` while fewer reveal nothing; checksums and a tag catch
  damaged and forged shares (ADR 0084).
- Copy detection: `copyProtect` fills a code's centre with noise seeded
  from a secret, and `checkCopy` scores a photo of it to tell an original
  print from a copy; tuned on simulation only (ADR 0079).
- Phone handshake: `QrHandshake` lets two phones exchange payloads offline
  through offer, answer and confirm codes, with six digits for the users
  to compare (ADR 0075).
- Sealed codes: `QrSealer` encrypts a payload to a `QrRecipient`'s X25519
  key with HKDF-SHA256 and ChaCha20-Poly1305 (ADR 0069).
- Rotating ticket codes: `QrRotatingCode`, `QrRotationResult` and
  `QrRotationStatus` (ADR 0055).
- First release: `QrSigner` signs payloads with Ed25519, and `QrTrust`
  verifies scanned codes as verified, forged, from an unknown signer, or
  unsigned (ADR 0054).
