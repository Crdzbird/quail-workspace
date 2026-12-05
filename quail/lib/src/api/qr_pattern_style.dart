/// Line and dot patterns drawn over the modules (ADR 0029).
enum QrPatternStyle {
  /// One spiral from the centre of the code, like a spiroglyph.
  spiral,

  /// Circles around the centre.
  concentric,

  /// Horizontal lines bent by a wave.
  waveLines,

  /// Circles bent into a guilloche rosette.
  rosette,

  /// Circles with eight petals.
  mandala,

  /// Vertical lines warped in both directions.
  opArt,

  /// Dots on a 45 degree grid.
  halftone,
}
