/// Why a detected symbol was not decoded (only with `returnErrors`).
enum QrReadError {
  /// Decoded.
  none,

  /// The symbol's format or structure was invalid.
  format,

  /// Error correction failed.
  checksum,

  /// The symbol uses an unsupported feature.
  unsupported,
}
