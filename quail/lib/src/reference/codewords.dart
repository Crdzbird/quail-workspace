import 'dart:math' as math;

import 'package:quail/src/reference/bit_buffer.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/qr_tables.dart';
import 'package:quail/src/reference/reed_solomon.dart';
import 'package:quail/src/reference/segment.dart';
import 'package:quail/src/reference/symbol_geometry.dart';

/// Total bits of [segments] at [version], or -1 when a count overflows.
int segmentsBitLength(List<Segment> segments, int version) {
  var total = 0;
  for (final segment in segments) {
    final countBits = segment.mode.charCountBits(version);
    if (countBits > 0 && segment.numChars >= 1 << countBits) {
      return -1;
    }
    total += 4 + countBits + segment.bits.length;
  }
  return total;
}

/// Data codewords with terminator and pad codewords, before error correction.
List<int> dataCodewords(List<Segment> segments, int version, EccLevel ecc) {
  final buffer = BitBuffer();
  for (final segment in segments) {
    buffer
      ..append(segment.mode.modeBits, 4)
      ..append(segment.numChars, segment.mode.charCountBits(version))
      ..appendAll(segment.bits);
  }
  final capacity = numDataCodewords(ecc, version) * 8;
  buffer
    ..append(0, math.min(4, capacity - buffer.length))
    ..append(0, (8 - buffer.length % 8) % 8);
  for (var pad = 0xEC; buffer.length < capacity; pad ^= 0xEC ^ 0x11) {
    buffer.append(pad, 8);
  }
  return [
    for (var i = 0; i < buffer.length; i += 8)
      buffer.bits
          .sublist(i, i + 8)
          .fold(0, (value, bit) => value << 1 | (bit ? 1 : 0)),
  ];
}

/// Data plus error correction codewords, split into blocks and interleaved.
List<int> interleavedCodewords(List<int> data, int version, EccLevel ecc) {
  final blocks = numBlocks(ecc, version);
  final eccLength = eccCodewordsPerBlock(ecc, version);
  final raw = numRawDataModules(version) ~/ 8;
  final shortBlocks = blocks - raw % blocks;
  final shortData = raw ~/ blocks - eccLength;
  final generator = generatorPolynomial(eccLength);
  final dataBlocks = <List<int>>[];
  final eccBlocks = <List<int>>[];
  var offset = 0;
  for (var i = 0; i < blocks; i++) {
    final length = shortData + (i < shortBlocks ? 0 : 1);
    dataBlocks.add(data.sublist(offset, offset + length));
    eccBlocks.add(remainder(dataBlocks.last, generator));
    offset += length;
  }
  return [
    for (var column = 0; column <= shortData; column++)
      for (final block in dataBlocks)
        if (column < block.length) block[column],
    for (var column = 0; column < eccLength; column++)
      for (final block in eccBlocks) block[column],
  ];
}
