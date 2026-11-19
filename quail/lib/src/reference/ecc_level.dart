/// Error correction level of a QR code symbol.
enum EccLevel {
  /// Recovers about 7% of codewords.
  low(1),

  /// Recovers about 15% of codewords.
  medium(0),

  /// Recovers about 25% of codewords.
  quartile(3),

  /// Recovers about 30% of codewords.
  high(2);

  new(this.formatBits);

  /// The two-bit code in the format information (ISO/IEC 18004:2015
  /// Table 12).
  final int formatBits;
}
