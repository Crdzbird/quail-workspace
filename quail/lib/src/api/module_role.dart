/// What a module of a symbol is for (ISO/IEC 18004:2015 section 6.3).
enum ModuleRole {
  /// Data or error correction codeword module (or remainder bit).
  data,

  /// Finder pattern ring (dark outer ring and light inner ring).
  finderFrame,

  /// Finder pattern 3x3 centre.
  finderBall,

  /// Light separator around a finder.
  separator,

  /// Timing pattern.
  timing,

  /// Alignment pattern ring.
  alignmentFrame,

  /// Alignment pattern centre.
  alignmentBall,

  /// Format information.
  format,

  /// Version information.
  version,

  /// The always-dark module.
  darkModule,
}
