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

  /// A squircle, |x|^6 + |y|^6 inside the square (ADR 0030).
  squircle,

  /// Eight shallow lobes; balls only.
  flower,

  /// Four lobes; balls only.
  petals,

  /// One round dot per ring module; frames only.
  dotted,
}
