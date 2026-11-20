import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/read_raster.dart';

Future<void> main() async {
  await useCore();
  const text = 'https://example.com/logo-check';
  final code = const QrEncoder(
    options: EncodeOptions(ecc: EccLevel.high, minVersion: 10),
  ).encode(text);

  test('a centred logo fits, keeps the alignment pattern and decodes', () {
    const logo = QrLogo(
      width: 9,
      height: 9,
      shape: LogoShape.roundedRect,
      cornerRadius: 2,
    );
    final solution = solveLogo(code, logo);
    expect(solution.fits, isTrue);
    expect(solution.worstAffected, lessThanOrEqualTo(solution.allowed));
    expect(solution.keptAlignment, 25);
    expect(solution.hidden, hasLength(code.size * code.size));
    expect(solution.maxWidth, greaterThanOrEqualTo(9));
    expect(logo.resized(4, 4).cornerRadius, closeTo(2 * 4 / 9, 1e-9));
    final geometry = const QrRenderer().geometry(code, hidden: solution.hidden);
    final plain = const QrRenderer().geometry(code);
    expect(geometry.ir.length, isNot(plain.ir.length));
    final raster = geometry.rasterize(5);
    expect(readRaster(raster), text);
  });

  test('refuses finders, oversized logos and strict alignment overlap', () {
    final finder = solveLogo(
      code,
      const QrLogo(width: 3, height: 3, centerX: 3, centerY: 3),
    );
    expect(finder.verdict, LogoVerdict.touchesFunctionPatterns);
    expect(finder.hidden, isEmpty);
    final huge = solveLogo(code, const QrLogo(width: 40, height: 40));
    expect(huge.fits, isFalse);
    final strict = solveLogo(
      code,
      const QrLogo(width: 6, height: 6, keepAlignment: false),
    );
    expect(strict.verdict, LogoVerdict.touchesFunctionPatterns);
    final budget = solveLogo(
      code,
      const QrLogo(width: 15, height: 15, budget: 0.1),
    );
    expect(budget.verdict, LogoVerdict.exceedsBudget);
  });

  test('reports invalid logos and masks', () {
    expect(
      () => solveLogo(code, const QrLogo(width: 0, height: 4)),
      throwsA(isA<QuailException>()),
    );
    expect(
      () => const QrRenderer().geometry(code, hidden: Uint8List(3)),
      throwsA(isA<QuailException>()),
    );
  });
}
