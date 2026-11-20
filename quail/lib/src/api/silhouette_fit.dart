/// What a code's outline must contain (ADR 0021, ADR 0024).
enum SilhouetteFit {
  /// The symbol and one module of quiet zone: the outline may cut through
  /// the rest of the quiet zone's corners, so it sits close to the code,
  /// and the one module keeps it readable on dark pages. Decoration never
  /// enters the quiet zone.
  symbol,

  /// The symbol and its whole quiet zone.
  quietZone,

  /// Seamless (ADR 0024): decoration runs right up to the symbol in the
  /// data's style, so the outline reads as one shape made of modules, such
  /// as a heart or a circle. Only an L of light cells outside each finder
  /// pattern stays clear, which keeps every measured code readable.
  /// `QrStyle.quietZone` has no effect; `outerPadding` still applies.
  seamless,
}
