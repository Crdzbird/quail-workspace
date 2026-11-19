/// What kind of data a symbol carries, as zxing-cpp reports it.
enum QrContentType {
  /// Text in a known character set.
  text,

  /// Binary data.
  binary,

  /// Text and binary segments.
  mixed,

  /// GS1 element strings.
  gs1,

  /// ISO/IEC 15434 messages.
  iso15434,

  /// An ECI the reader does not know.
  unknownEci,
}
