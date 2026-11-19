import 'package:quail/src/reference/bit_buffer.dart';
import 'package:quail/src/reference/segment.dart';
import 'package:quail/src/reference/segment_mode.dart';

/// A Kanji segment from Shift JIS double-byte characters, or null when the
/// length is odd or a pair is outside 0x8140-0x9FFC and 0xE040-0xEBBF.
Segment? makeKanji(List<int> sjis) {
  if (sjis.length.isOdd) {
    return null;
  }
  final buffer = BitBuffer();
  for (var i = 0; i < sjis.length; i += 2) {
    final code = sjis[i] << 8 | sjis[i + 1];
    final trail = sjis[i + 1];
    final base = code >= 0x8140 && code <= 0x9FFC
        ? 0x8140
        : (code >= 0xE040 && code <= 0xEBBF ? 0xC140 : 0);
    if (base == 0 || trail < 0x40 || trail > 0xFC || trail == 0x7F) {
      return null;
    }
    final offset = code - base;
    buffer.append((offset >> 8) * 0xC0 + (offset & 0xFF), 13);
  }
  return Segment(
    mode: SegmentMode.kanji,
    numChars: sjis.length ~/ 2,
    bits: buffer.bits,
  );
}
