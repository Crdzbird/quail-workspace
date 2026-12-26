import 'dart:math' as math;

/// The 41 characters of compressed payloads (ADR 0068): QR alphanumeric
/// characters that need no escaping in a URL path or fragment and are
/// never removed as dot segments.
const String base41Alphabet = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ$*+-:';

/// [bytes] as base 41 text: three characters for every two bytes, two for
/// a last odd byte, least significant digit first.
String base41Encode(List<int> bytes) {
  final out = StringBuffer();
  for (var i = 0; i < bytes.length; i += 2) {
    final pair = i + 1 < bytes.length;
    var value = pair ? bytes[i] * 256 + bytes[i + 1] : bytes[i];
    for (var k = 0; k < (pair ? 3 : 2); k++) {
      out.write(base41Alphabet[value % 41]);
      value ~/= 41;
    }
  }
  return out.toString();
}

/// The bytes of base 41 [text], or null when it is not valid.
List<int>? base41Decode(String text) {
  if (text.length % 3 == 1) {
    return null;
  }
  final out = <int>[];
  for (var i = 0; i < text.length; i += 3) {
    final n = math.min(3, text.length - i);
    var value = 0;
    for (var k = n - 1; k >= 0; k--) {
      final digit = base41Alphabet.indexOf(text[i + k]);
      if (digit < 0) {
        return null;
      }
      value = value * 41 + digit;
    }
    if (value >= (n == 3 ? 65536 : 256)) {
      return null;
    }
    out.addAll(n == 3 ? [value ~/ 256, value % 256] : [value]);
  }
  return out;
}
