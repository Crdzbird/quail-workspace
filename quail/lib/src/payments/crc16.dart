import 'dart:convert';

/// CRC-16/CCITT-FALSE (polynomial 0x1021, start 0xFFFF) of [text] as four
/// uppercase hex digits, the checksum of EMV merchant codes.
String emvCrc(String text) {
  var crc = 0xFFFF;
  for (final byte in utf8.encode(text)) {
    crc ^= byte << 8;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 0x8000) != 0 ? ((crc << 1) ^ 0x1021) : crc << 1;
      crc &= 0xFFFF;
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}
