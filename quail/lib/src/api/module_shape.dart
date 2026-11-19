/// Shape of data, timing and decoration modules.
enum ModuleShape {
  /// Square; full-size squares merge into seamless outlines.
  square,

  /// Square with rounded corners.
  rounded,

  /// Circle (dot).
  circle,

  /// Diamond.
  diamond,

  /// Adjacent modules merge; outer corners are rounded.
  connected,

  /// Adjacent modules merge; outer and inner corners are rounded.
  liquid,
}
