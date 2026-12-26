import 'dart:math' as math;

const String _alphabet = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:';

/// [bytes] in Base45 (RFC 9285): the QR alphanumeric characters, three
/// for every two bytes and two for a last odd byte.
String base45Encode(List<int> bytes) {
  final out = StringBuffer();
  for (var i = 0; i < bytes.length; i += 2) {
    final pair = i + 1 < bytes.length;
    var value = pair ? bytes[i] * 256 + bytes[i + 1] : bytes[i];
    for (var k = 0; k < (pair ? 3 : 2); k++) {
      out.write(_alphabet[value % 45]);
      value ~/= 45;
    }
  }
  return out.toString();
}

/// The bytes of Base45 [text] (RFC 9285), or null when it is not valid.
List<int>? base45Decode(String text) {
  if (text.length % 3 == 1) {
    return null;
  }
  final out = <int>[];
  for (var i = 0; i < text.length; i += 3) {
    final n = math.min(3, text.length - i);
    var value = 0;
    for (var k = n - 1; k >= 0; k--) {
      final digit = _alphabet.indexOf(text[i + k]);
      if (digit < 0) {
        return null;
      }
      value = value * 45 + digit;
    }
    if (value >= (n == 3 ? 65536 : 256)) {
      return null;
    }
    out.addAll(n == 3 ? [value ~/ 256, value % 256] : [value]);
  }
  return out;
}
