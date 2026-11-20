/// What the scannability analyzer checks (ADR 0022).
enum QrScanCheck {
  /// Erroneous codewords in the worst block as a share of what its error
  /// correction repairs (above 1 cannot be read).
  codewords,

  /// Worst deviation of a finder pattern from 1:1:3:1:1 on its row, column
  /// and diagonals, in modules (1 is broken).
  finders,

  /// Worst deviation of a timing pattern run from one module, in modules.
  timing,

  /// Worst deviation of an alignment pattern from 1:1:1, in modules.
  alignment,

  /// Wrong modules in the better copy of the format or version
  /// information (4 or more cannot be repaired).
  format,

  /// Light margin outside the symbol around its finder patterns, in
  /// modules (counted up to 4).
  quietZone,

  /// Mean share of a dark module's cell that is inked, 0 to 1.
  ink,

  /// Worst WCAG contrast ratio between dark and light modules, 1 to 21.
  contrast,

  /// Drawn size of a module in device pixels.
  modulePixels,
}
