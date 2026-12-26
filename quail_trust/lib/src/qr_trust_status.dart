/// What verifying a scanned payload found (ADR 0054).
enum QrTrustStatus {
  /// No signature: who made the code is unknown, as with any QR code.
  unsigned,

  /// Signed by a trusted key, and unchanged since.
  verified,

  /// Signed, but by a key this app does not trust.
  unknownSigner,

  /// Claims a trusted key, but the signature does not match: changed or
  /// faked. Warn the user.
  forged,
}
