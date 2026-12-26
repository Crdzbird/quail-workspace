/// [value], 0 or more, in 7 bit groups, low group first, the high bit set
/// on all but the last (ADR 0068).
List<int> varint(int value) {
  final out = <int>[];
  var rest = value;
  while (rest >= 128) {
    out.add(rest % 128 + 128);
    rest ~/= 128;
  }
  return out..add(rest);
}

/// The value at the start of [bytes] and the bytes it used, or null when
/// [bytes] ends first or the value would pass 2^35.
(int, int)? readVarint(List<int> bytes) {
  var value = 0;
  var scale = 1;
  for (var i = 0; i < bytes.length && i < 5; i++) {
    value += bytes[i] % 128 * scale;
    if (bytes[i] < 128) {
      return (value, i + 1);
    }
    scale *= 128;
  }
  return null;
}
