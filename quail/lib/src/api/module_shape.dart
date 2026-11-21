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

  /// Runs of modules along each row become one bar (ADR 0025); set the
  /// radius to half the scale for pill ends.
  barsHorizontal,

  /// Runs of modules along each column become one bar.
  barsVertical,

  /// Dots linked to their diagonal neighbours, like a chain.
  chain,

  /// Dots linked to their diagonal, row and column neighbours.
  chainFull,
}
