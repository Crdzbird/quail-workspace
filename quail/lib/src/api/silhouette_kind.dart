/// The kinds of outline (ADR 0021); indexes match the C ABI.
enum SilhouetteKind {
  /// The square symbol and quiet zone, no decoration.
  square,

  /// A circle.
  circle,

  /// A square with rounded corners.
  roundedSquare,

  /// A superellipse.
  squircle,

  /// Any closed polygon, including the presets and regular polygons.
  polygon,
}
