import 'dart:typed_data';

const String _alphabet = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-.';

const List<int> _chars = [0, 2, 4, 5];

/// [bytes] in Matter's base 38: three bytes, little endian, become five
/// characters, least significant first; two become four and one two.
String base38Encode(Uint8List bytes) {
  final out = StringBuffer();
  for (var i = 0; i < bytes.length; i += 3) {
    final n = bytes.length - i < 3 ? bytes.length - i : 3;
    var v = 0;
    for (var k = n - 1; k >= 0; k--) {
      v = (v << 8) | bytes[i + k];
    }
    for (var c = 0; c < _chars[n]; c++) {
      out.write(_alphabet[v % 38]);
      v ~/= 38;
    }
  }
  return out.toString();
}

/// The bytes of base 38 [text], or null when it is not valid.
Uint8List? base38Decode(String text) {
  final out = <int>[];
  for (var i = 0; i < text.length; i += 5) {
    final chunk = text.substring(i, i + 5 > text.length ? text.length : i + 5);
    final n = _chars.indexOf(chunk.length);
    if (n < 1) {
      return null;
    }
    var v = 0;
    for (var c = chunk.length - 1; c >= 0; c--) {
      final d = _alphabet.indexOf(chunk[c]);
      if (d < 0) {
        return null;
      }
      v = v * 38 + d;
    }
    if (v >= 1 << (8 * n)) {
      return null;
    }
    for (var k = 0; k < n; k++) {
      out.add((v >> (8 * k)) & 0xFF);
    }
  }
  return Uint8List.fromList(out);
}
