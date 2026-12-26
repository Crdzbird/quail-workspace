/// The CRC-16 of [bytes] (CCITT-FALSE: polynomial 0x1021, start 0xFFFF):
/// 0x29B1 for the ASCII digits 1 to 9.
int crc16(List<int> bytes) {
  var c = 0xFFFF;
  for (final b in bytes) {
    c ^= b << 8;
    for (var i = 0; i < 8; i++) {
      c = (c & 0x8000) != 0 ? (c << 1) ^ 0x1021 : c << 1;
      c &= 0xFFFF;
    }
  }
  return c;
}
