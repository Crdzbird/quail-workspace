/// Whether a logo fits a code (ADR 0015).
enum LogoVerdict {
  /// The logo fits within the error correction budget.
  fits,

  /// The logo overlaps a finder, timing, format or version pattern or
  /// leaves the symbol.
  touchesFunctionPatterns,

  /// Some block would lose more codewords than the budget allows.
  exceedsBudget,
}
