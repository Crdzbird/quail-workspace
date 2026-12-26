/// Data mode of a segment (ISO/IEC 18004:2015 Table 2).
enum SegmentMode {
  /// Digits 0-9, three per 10 bits.
  numeric(1, [10, 12, 14]),

  /// The 45-character alphanumeric set, two per 11 bits.
  alphanumeric(2, [9, 11, 13]),

  /// Arbitrary bytes, eight bits each.
  byte(4, [8, 16, 16]),

  /// Shift JIS double-byte characters, 13 bits each.
  kanji(8, [8, 10, 12]),

  /// An Extended Channel Interpretation designator.
  eci(7, [0, 0, 0]),

  /// A structured append header: position, count and parity (ISO/IEC
  /// 18004:2015 8.3; ADR 0056).
  structuredAppend(3, [0, 0, 0]);

  new(this.modeBits, this._countBits);

  /// The four-bit mode indicator.
  final int modeBits;

  final List<int> _countBits;

  /// Bits of the character count indicator at [version] (Table 3).
  int charCountBits(int version) {
    final group = version <= 9 ? 0 : (version <= 26 ? 1 : 2);
    return _countBits[group];
  }
}
