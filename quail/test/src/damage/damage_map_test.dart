import 'package:quail/quail.dart';
import 'package:quail/src/damage/codeword_blocks.dart';
import 'package:quail/src/reference/qr_tables.dart';
import 'package:quail/src/reference/symbol_geometry.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

QrCode _code(int version, EccLevel ecc) => QrEncoder(
  options: EncodeOptions(
    ecc: ecc,
    minVersion: version,
    maxVersion: version,
    boostEcc: false,
  ),
).encode('damage');

void main() {
  setUpAll(useCore);

  test('blocks correct what ISO/IEC 18004 Table 9 says', () {
    expect(correctableCodewords(1, EccLevel.low), 2);
    expect(correctableCodewords(1, EccLevel.high), 8);
    expect(correctableCodewords(5, EccLevel.quartile), 9);
    expect(correctableCodewords(40, EccLevel.high), 15);
  });

  test('every block holds its data and error correction modules', () {
    for (final (version, ecc) in [
      (1, EccLevel.low),
      (5, EccLevel.quartile),
      (7, EccLevel.high),
      (15, EccLevel.medium),
      (40, EccLevel.low),
    ]) {
      final map = QrDamageMap.of(_code(version, ecc));
      final blocks = numBlocks(ecc, version);
      final eccLength = eccCodewordsPerBlock(ecc, version);
      final raw = numRawDataModules(version) ~/ 8;
      final short = blocks - raw % blocks;
      final shortData = raw ~/ blocks - eccLength;
      final counts = List.filled(blocks, 0);
      for (final b in map.blocks) {
        if (b >= 0) {
          counts[b]++;
        }
      }
      expect(counts, [
        for (var b = 0; b < blocks; b++)
          8 * (shortData + (b < short ? 0 : 1) + eccLength),
      ], reason: '$version $ecc');
    }
  });

  test('finders weigh most, data by its block margin', () {
    final map = QrDamageMap.of(_code(1, EccLevel.high));
    expect(map.weightAt(0, 0), 1);
    expect(map.weightAt(20, 20), closeTo(1 / 8, 1e-6));
    expect(map.meanIn(0, 0, 7, 7), 1);
    final low = QrDamageMap.of(_code(1, EccLevel.low));
    expect(low.weightAt(20, 20), closeTo(1 / 2, 1e-6));
  });

  test('high correction survives more scratches than low', () {
    QrDamageResult run(EccLevel ecc, {bool spare = true}) =>
        scratchTest(_code(5, ecc), 'damage', trials: 8, spareFinders: spare);
    final high = run(EccLevel.high);
    final low = run(EccLevel.low);
    expect(high.survived, hasLength(8));
    expect(high.mean, greaterThan(low.mean * 1.5));
    expect(high.worst, lessThanOrEqualTo(high.mean));
    expect(run(EccLevel.high).survived, high.survived);
    expect(run(EccLevel.high, spare: false).mean, lessThan(high.mean));
  });
}
