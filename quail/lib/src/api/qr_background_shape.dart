/// The shape a background fills (ADR 0021).
enum QrBackgroundShape {
  /// The code's outline: a circle code gets a circular background. Codes
  /// without an outline get a rectangle.
  outline,

  /// The whole canvas as a rectangle, with an optional corner radius.
  rectangle,
}
