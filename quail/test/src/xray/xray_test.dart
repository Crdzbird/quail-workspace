import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

QrCode _code(int version, EccLevel ecc, int mask) => QrEncoder(
  options: EncodeOptions(
    ecc: ecc,
    minVersion: version,
    maxVersion: version,
    mask: mask,
    boostEcc: false,
  ),
).encode('x-ray');

const List<(int, EccLevel, int, int, int, int)> _table = [
  (1, EccLevel.medium, 26, 16, 1, 0),
  (2, EccLevel.low, 44, 34, 1, 7),
  (5, EccLevel.quartile, 134, 62, 4, 7),
  (7, EccLevel.low, 196, 156, 2, 0),
  (10, EccLevel.high, 346, 122, 8, 0),
  (14, EccLevel.medium, 581, 365, 9, 3),
  (21, EccLevel.quartile, 1156, 512, 23, 4),
  (40, EccLevel.low, 3706, 2956, 25, 0),
];

void main() {
  setUpAll(useCore);

  test('codeword counts match ISO/IEC 18004 Tables 1 and 9', () {
    for (final (v, ecc, total, data, blocks, remainder) in _table) {
      final x = QrXray.of(_code(v, ecc, v % 8));
      final why = '$v ${ecc.name}';
      expect(x.totalCodewords, total, reason: why);
      expect(x.dataCodewords, data, reason: why);
      expect(x.eccCodewords, total - data, reason: why);
      expect(x.blockCount, blocks, reason: why);
      expect(x.count(QrXrayPart.remainder), remainder, reason: why);
      expect(x.count(QrXrayPart.data), 8 * data, reason: why);
      expect(x.count(QrXrayPart.errorCorrection), 8 * (total - data));
      final words = <int>{};
      for (var y = 0; y < x.size; y++) {
        for (var i = 0; i < x.size; i++) {
          words.add(x.codewordAt(i, y));
        }
      }
      expect(words, {-1, for (var w = 0; w < total; w++) w}, reason: why);
    }
  });

  test('every module is classified exactly once', () {
    for (final (v, ecc, _, _, _, _) in _table) {
      final x = QrXray.of(_code(v, ecc, 0));
      final n = x.size;
      final k = v == 1 ? 0 : v ~/ 7 + 2;
      final alignment = v == 1 ? 0 : 25 * (k * k - 3);
      final counts = {for (final p in QrXrayPart.values) p: x.count(p)};
      expect(counts.values.reduce((a, b) => a + b), n * n);
      expect(counts[QrXrayPart.finder], 3 * 49);
      expect(counts[QrXrayPart.separator], 3 * 15);
      expect(counts[QrXrayPart.alignment], alignment, reason: '$v');
      expect(
        counts[QrXrayPart.timing],
        2 * (n - 16) - (v == 1 ? 0 : 10 * (k - 2)),
      );
      expect(counts[QrXrayPart.format], 30);
      expect(counts[QrXrayPart.darkModule], 1);
      expect(counts[QrXrayPart.version], v >= 7 ? 36 : 0);
    }
  });

  test('bits, blocks and the mask follow the code', () {
    final code = _code(5, EccLevel.quartile, 3);
    final x = QrXray.of(code);
    final bitsOf = <int, Set<int>>{};
    var inverted = 0;
    for (var y = 0; y < x.size; y++) {
      for (var i = 0; i < x.size; i++) {
        final w = x.codewordAt(i, y);
        if (w >= 0) {
          (bitsOf[w] ??= {}).add(x.bitAt(i, y));
          expect(x.blockAt(i, y), inInclusiveRange(0, x.blockCount - 1));
        }
        inverted += x.maskedAt(i, y) ? 1 : 0;
        final region = x.partAt(i, y).index >= QrXrayPart.data.index;
        expect(x.maskedAt(i, y), region && (i + y) % 3 == 0);
      }
    }
    expect(bitsOf.values.every((b) => b.length == 8), isTrue);
    expect(inverted, greaterThan(0));
    expect(x.partAt(0, 0), QrXrayPart.finder);
    expect(x.partAt(8, x.size - 8), QrXrayPart.darkModule);
    expect(x.codewordCentre(0).x, greaterThan(x.size - 3));
  });
}
