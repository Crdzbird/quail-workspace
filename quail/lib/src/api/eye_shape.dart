/// Shape of a finder or alignment frame or ball.
enum EyeShape {
  /// Square.
  square,

  /// Square with per-corner radii.
  rounded,

  /// Circle.
  circle,

  /// Diamond; balls only.
  diamond,

  /// Drawn module by module with the data style.
  asData,
}
