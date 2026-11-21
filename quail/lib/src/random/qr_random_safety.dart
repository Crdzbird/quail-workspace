/// How far a random look may go (ADR 0027).
enum QrRandomSafety {
  /// Only choices inside the safe envelope, a contrast of at least 4.5,
  /// and re-rolled until the analyzer's verdict is ok.
  scannable,

  /// Every option the library has; the analyzer's verdict comes with the
  /// look so the caller decides.
  anything,
}
