## 1.0.0

- Rotating ticket codes: `QrRotatingCode`, `QrRotationResult` and
  `QrRotationStatus` (ADR 0055).
- First release: `QrSigner` signs payloads with Ed25519, and `QrTrust`
  verifies scanned codes as verified, forged, from an unknown signer, or
  unsigned (ADR 0054).
