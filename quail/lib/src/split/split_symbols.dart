import 'dart:convert';

import 'package:quail/src/reference/bit_buffer.dart';
import 'package:quail/src/reference/build_symbol.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/reference/segment.dart';
import 'package:quail/src/reference/segment_factory.dart';
import 'package:quail/src/reference/segment_mode.dart';
import 'package:quail/src/reference/symbol_geometry.dart';

Segment _header(int index, int count, int parity) {
  final b = BitBuffer()
    ..append(index, 4)
    ..append(count - 1, 4)
    ..append(parity, 8);
  return Segment(mode: SegmentMode.structuredAppend, numChars: 0, bits: b.bits);
}

int _capacity(int version, EccLevel ecc, {required bool utf8Eci}) {
  final overhead =
      20 + (utf8Eci ? 12 : 0) + 4 + SegmentMode.byte.charCountBits(version);
  return (numDataCodewords(ecc, version) * 8 - overhead) ~/ 8;
}

List<List<int>> _chunks(List<int> bytes, int target) {
  final out = <List<int>>[];
  var start = 0;
  while (start < bytes.length) {
    var end = start + target < bytes.length ? start + target : bytes.length;
    while (end < bytes.length && (bytes[end] & 0xC0) == 0x80) {
      end++;
    }
    out.add(bytes.sublist(start, end));
    start = end;
  }
  return out;
}

/// [text] split over linked QR codes with structured append headers (ADR
/// 0056): as few as [maxVersion] allows, up to 16, parts of even size cut
/// between characters, UTF-8 marked with ECI 26, all at the smallest
/// version that holds the largest part. Throws an [ArgumentError] when 16
/// codes are not enough.
List<QrCode> splitCodes(
  String text, {
  EccLevel ecc = EccLevel.medium,
  int maxVersion = 10,
}) {
  final bytes = utf8.encode(text);
  final eci = bytes.any((b) => b >= 0x80);
  final parity = bytes.fold(0, (a, b) => a ^ b);
  final most = _capacity(maxVersion, ecc, utf8Eci: eci);
  for (var n = (bytes.length / most).ceil(); n <= 16; n++) {
    final parts = _chunks(bytes, (bytes.length / n).ceil());
    final largest = parts.map((p) => p.length).reduce((a, b) => a > b ? a : b);
    if (parts.length > 16 || largest > most) {
      continue;
    }
    var version = 1;
    while (_capacity(version, ecc, utf8Eci: eci) < largest) {
      version++;
    }
    return [
      for (var i = 0; i < parts.length; i++)
        buildSymbol(
          [
            _header(i, parts.length, parity),
            if (eci) makeEci(26),
            makeBytes(parts[i]),
          ],
          version,
          ecc,
          -1,
        ),
    ];
  }
  throw ArgumentError.value(text.length, 'text', 'needs more than 16 codes');
}
