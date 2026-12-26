/// Kinds of colour vision the contrast checks can simulate (ADR 0037).
enum QrColorVision {
  /// Typical colour vision: colours are unchanged.
  typical,

  /// No red cones (about 1% of men).
  protanopia,

  /// No green cones (about 1% of men).
  deuteranopia,

  /// No blue cones (rare).
  tritanopia,
}
