import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/qr_tables.dart';
import 'package:quail/src/reference/symbol_geometry.dart';

const Map<(int, EccLevel), int> _misdecode = {
  (1, EccLevel.low): 3,
  (1, EccLevel.medium): 2,
  (1, EccLevel.quartile): 1,
  (1, EccLevel.high): 1,
  (2, EccLevel.low): 2,
  (3, EccLevel.low): 1,
};

/// The block that carries interleaved codeword [index] of a symbol of
/// [version] at [ecc] (ISO/IEC 18004:2015 7.6).
int blockOfCodeword(int index, int version, EccLevel ecc) {
  final blocks = numBlocks(ecc, version);
  final eccLength = eccCodewordsPerBlock(ecc, version);
  final raw = numRawDataModules(version) ~/ 8;
  final short = blocks - raw % blocks;
  final shortData = raw ~/ blocks - eccLength;
  final data = short * shortData + (blocks - short) * (shortData + 1);
  if (index >= data) {
    return (index - data) % blocks;
  }
  if (index < shortData * blocks) {
    return index % blocks;
  }
  return short + index - shortData * blocks;
}

/// Codewords each block can correct: half its error correction codewords,
/// less those kept for misdecode protection in the smallest symbols
/// (ISO/IEC 18004:2015 Table 9).
int correctableCodewords(int version, EccLevel ecc) =>
    (eccCodewordsPerBlock(ecc, version) - (_misdecode[(version, ecc)] ?? 0)) ~/
    2;
