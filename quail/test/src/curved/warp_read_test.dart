import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/bottle';

bool _reads(QrWarpedCode printed, int pixels, {QrWarp? from}) =>
    decodeFrame(printed.cameraView(from: from, pixels: pixels))
        .results
        .firstOrNull
        ?.text ==
    _text;

void main() {
  setUpAll(useCore);

  test(
    'a pre-warped label reads on a narrow bottle where a plain one fails',
    () {
      final code = const QrEncoder(options: EncodeOptions(minVersion: 6))
          .encode(_text);
      const bottle = QrCylinderWarp(diameterMm: 40, distanceMm: 250);
      final pre = warpCode(code, bottle, widthMm: 30);
      final plain = warpCode(code, bottle, widthMm: 30, prewarp: false);
      expect(_reads(pre, 240), isTrue);
      expect(_reads(plain, 240), isFalse);
      expect(pre.bounds.width, greaterThan(plain.bounds.width));
    },
  );

  test('an anamorphic floor code reads at 10 degrees, a plain one not', () {
    final code = const QrEncoder().encode(_text);
    const floor = QrAngledWarp(heightMm: 1600, distanceMm: 9074);
    final pre = warpCode(code, floor, widthMm: 300);
    final plain = warpCode(code, floor, widthMm: 300, prewarp: false);
    expect(_reads(pre, 360), isTrue);
    expect(_reads(plain, 360), isFalse);
    expect(pre.bounds.height, greaterThan(5 * pre.bounds.width));
  });

  test('a floor code still reads from farther than designed', () {
    final code = const QrEncoder().encode(_text);
    const floor = QrAngledWarp(heightMm: 1600, distanceMm: 6000);
    final pre = warpCode(code, floor, widthMm: 300);
    const farther = QrAngledWarp(heightMm: 1600, distanceMm: 8000);
    const nearer = QrAngledWarp(heightMm: 1600, distanceMm: 3000);
    expect(_reads(pre, 360, from: farther), isTrue);
    expect(_reads(pre, 360, from: nearer), isFalse);
  });
}
