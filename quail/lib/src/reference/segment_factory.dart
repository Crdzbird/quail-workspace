import 'package:quail/src/reference/bit_buffer.dart';
import 'package:quail/src/reference/segment.dart';
import 'package:quail/src/reference/segment_mode.dart';

const String _alphanumeric = r'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ $%*+-./:';

/// Whether [codePoint] is an ASCII digit.
bool isNumeric(int codePoint) => codePoint >= 0x30 && codePoint <= 0x39;

/// Index of [codePoint] in the alphanumeric table, or -1.
int alphanumericIndex(int codePoint) => codePoint > 0x7F
    ? -1
    : _alphanumeric.indexOf(String.fromCharCode(codePoint));

/// A numeric segment from ASCII digit code units.
Segment makeNumeric(List<int> digits) {
  final buffer = BitBuffer();
  for (var i = 0; i < digits.length; i += 3) {
    final take = digits.length - i >= 3 ? 3 : digits.length - i;
    var value = 0;
    for (var j = 0; j < take; j++) {
      value = value * 10 + digits[i + j] - 0x30;
    }
    buffer.append(value, take * 3 + 1);
  }
  return Segment(
    mode: SegmentMode.numeric,
    numChars: digits.length,
    bits: buffer.bits,
  );
}

/// An alphanumeric segment from ASCII code units in the alphanumeric table.
Segment makeAlphanumeric(List<int> text) {
  final buffer = BitBuffer();
  var i = 0;
  for (; i + 1 < text.length; i += 2) {
    final value =
        alphanumericIndex(text[i]) * 45 + alphanumericIndex(text[i + 1]);
    buffer.append(value, 11);
  }
  if (i < text.length) {
    buffer.append(alphanumericIndex(text[i]), 6);
  }
  return Segment(
    mode: SegmentMode.alphanumeric,
    numChars: text.length,
    bits: buffer.bits,
  );
}

/// A byte segment holding [data] unchanged.
Segment makeBytes(List<int> data) {
  final buffer = BitBuffer();
  for (final value in data) {
    buffer.append(value, 8);
  }
  return Segment(
    mode: SegmentMode.byte,
    numChars: data.length,
    bits: buffer.bits,
  );
}

/// An ECI designator segment for [assignment] (0 to 999999).
Segment makeEci(int assignment) {
  final buffer = BitBuffer();
  if (assignment < 1 << 7) {
    buffer.append(assignment, 8);
  }
  if (assignment >= 1 << 7 && assignment < 1 << 14) {
    buffer
      ..append(2, 2)
      ..append(assignment, 14);
  }
  if (assignment >= 1 << 14) {
    buffer
      ..append(6, 3)
      ..append(assignment, 21);
  }
  return Segment(mode: SegmentMode.eci, numChars: 0, bits: buffer.bits);
}
