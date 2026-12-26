import 'package:quail/src/micro/micro_tables.dart';
import 'package:quail/src/reference/bit_buffer.dart';
import 'package:quail/src/reference/segment_factory.dart';

/// The simplest mode that holds [text], or null when Micro QR cannot
/// (characters outside ISO/IEC 8859-1).
MicroMode? microModeOf(String text) {
  final units = text.codeUnits;
  if (units.any((u) => u > 0xFF)) {
    return null;
  }
  if (units.every((u) => u >= 0x30 && u <= 0x39)) {
    return MicroMode.numeric;
  }
  if (units.every((u) => alphanumericIndex(u) >= 0)) {
    return MicroMode.alphanumeric;
  }
  return MicroMode.byte;
}

/// The mode indicator, count and data bits of [text] in [mode] for
/// [version], or null when the mode is not allowed or the count overflows.
BitBuffer? microBits(String text, MicroMode mode, int version) {
  final count = mode.countBits[version - 1];
  final u = text.codeUnits;
  if (count == 0 || u.length >= 1 << count) {
    return null;
  }
  final b = BitBuffer()
    ..append(mode.indicator, version - 1)
    ..append(u.length, count);
  var i = 0;
  while (i < u.length) {
    final n = switch (mode) {
      MicroMode.numeric => u.length - i >= 3 ? 3 : u.length - i,
      MicroMode.alphanumeric => u.length - i >= 2 ? 2 : 1,
      MicroMode.byte => 1,
    };
    final chunk = u.sublist(i, i + n);
    switch (mode) {
      case MicroMode.numeric:
        b.append(int.parse(String.fromCharCodes(chunk)), [0, 4, 7, 10][n]);
      case MicroMode.alphanumeric:
        b.append(
          n == 2
              ? alphanumericIndex(chunk[0]) * 45 + alphanumericIndex(chunk[1])
              : alphanumericIndex(chunk[0]),
          n == 2 ? 11 : 6,
        );
      case MicroMode.byte:
        b.append(chunk[0], 8);
    }
    i += n;
  }
  return b;
}
