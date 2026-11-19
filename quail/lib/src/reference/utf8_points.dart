/// A decoded code point and the UTF-8 bytes it used.
typedef CodePoint = ({int value, int length});

int _sequenceLength(int lead) {
  if (lead < 0x80) {
    return 1;
  }
  if (lead >= 0xC2 && lead <= 0xDF) {
    return 2;
  }
  if (lead >= 0xE0 && lead <= 0xEF) {
    return 3;
  }
  return lead >= 0xF0 && lead <= 0xF4 ? 4 : 0;
}

bool _validSecond(int lead, int second) {
  final (low, high) = switch (lead) {
    0xE0 => (0xA0, 0xBF),
    0xED => (0x80, 0x9F),
    0xF0 => (0x90, 0xBF),
    0xF4 => (0x80, 0x8F),
    _ => (0x80, 0xBF),
  };
  return second >= low && second <= high;
}

/// Decodes strict UTF-8 (RFC 3629); null on any invalid sequence.
List<CodePoint>? decodeUtf8(List<int> bytes) {
  final out = <CodePoint>[];
  var i = 0;
  while (i < bytes.length) {
    final lead = bytes[i];
    final length = _sequenceLength(lead);
    if (length == 0 || i + length > bytes.length) {
      return null;
    }
    if (length > 1 && !_validSecond(lead, bytes[i + 1])) {
      return null;
    }
    var value = lead & const [0x7F, 0x7F, 0x1F, 0x0F, 0x07][length];
    for (var j = 1; j < length; j++) {
      final next = bytes[i + j];
      if (next & 0xC0 != 0x80) {
        return null;
      }
      value = value << 6 | next & 0x3F;
    }
    out.add((value: value, length: length));
    i += length;
  }
  return out;
}
