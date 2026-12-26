/// What opening a scanned payload found (ADR 0069).
enum QrSealStatus {
  /// Sealed to this recipient, unchanged, and opened.
  opened,

  /// Sealed to another key.
  notForYou,

  /// Sealed to this recipient but changed, or not made by `QrSealer`:
  /// it does not authenticate.
  tampered,

  /// Starts like a sealed payload but is cut short, badly encoded or of an
  /// unknown version.
  malformed,

  /// Not a sealed payload.
  notSealed,
}
