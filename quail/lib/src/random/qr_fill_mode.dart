/// How the modules of a random look are coloured (ADR 0027).
enum QrFillMode {
  /// One colour.
  solid,

  /// A linear gradient through two or three colours.
  linearGradient,

  /// Each module one of a few colours (palette slots, ADR 0025).
  palette,
}
