/// What a code's outline must contain (ADR 0021).
enum SilhouetteFit {
  /// The symbol and one module of quiet zone: the outline may cut through
  /// the rest of the quiet zone's corners, so it sits close to the code,
  /// and the one module keeps it readable on dark pages. Decoration never
  /// enters the quiet zone.
  symbol,

  /// The symbol and its whole quiet zone.
  quietZone,
}
