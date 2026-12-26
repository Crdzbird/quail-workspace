/// What a module of a code is for, as the X-ray view shows it (ADR 0088,
/// ISO/IEC 18004:2015 section 6.3).
enum QrXrayPart {
  /// The three finder patterns, ring and centre.
  finder,

  /// The light separators around the finders.
  separator,

  /// The two timing patterns.
  timing,

  /// The alignment patterns, ring and centre.
  alignment,

  /// Both copies of the format information: level and mask.
  format,

  /// Both copies of the version information (versions 7 and up).
  version,

  /// The module that is always dark.
  darkModule,

  /// A bit of a data codeword.
  data,

  /// A bit of an error correction codeword.
  errorCorrection,

  /// A remainder bit after the last codeword.
  remainder,
}
