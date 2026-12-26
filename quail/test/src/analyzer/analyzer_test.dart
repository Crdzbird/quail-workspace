import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode('https://example.com/analyzer');
  final strong = const QrEncoder(
    options: EncodeOptions(ecc: EccLevel.high, minVersion: 10),
  ).encode('https://example.com/analyzer');

  test('a plain code is ideal on every core check', () {
    final report = const QrAnalyzer().analyze(code);
    expect(report.reasons, hasLength(7));
    expect(report.score, 100);
    expect(report.verdict, QrScanVerdict.ok);
    expect(report.problems, isEmpty);
    expect(report.reason(QrScanCheck.quietZone)!.value, 4);
    expect(report.reason(QrScanCheck.contrast), isNull);
    expect(report.flags, isEmpty);
  });

  test('contrast and module size are judged when given', () {
    final report = const QrAnalyzer().analyze(
      code,
      contrast: 2,
      modulePixels: 8,
    );
    expect(report.reasons, hasLength(9));
    expect(report.verdict, QrScanVerdict.risky);
    expect(report.problems.single.check, QrScanCheck.contrast);
    expect(
      const QrAnalyzer().analyze(code, contrast: 1.2).verdict,
      QrScanVerdict.failing,
    );
  });

  test('a missing quiet zone warns and is flagged', () {
    final report = const QrAnalyzer(style: QrStyle(quietZone: 0)).analyze(code);
    expect(report.reason(QrScanCheck.quietZone)!.value, 0);
    expect(report.verdict, QrScanVerdict.risky);
    expect(report.flags, contains(QrScanFlag.quietZoneBelowIso));
  });

  test('gapped finders and thin dots are not ok', () {
    const style = QrStyle(
      data: ModuleStyle(shape: ModuleShape.circle, scale: 0.3),
      finderFrame: EyeStyle(shape: EyeShape.asData),
      finderBall: EyeStyle(shape: EyeShape.asData),
    );
    final report = const QrAnalyzer(style: style).analyze(code);
    expect(report.verdict, isNot(QrScanVerdict.ok));
    expect(report.reason(QrScanCheck.ink)!.value, lessThan(0.2));
  });

  test('concave outlines, inversion and shaders are flagged', () {
    final report = QrAnalyzer(style: QrStyle(silhouette: QrSilhouette.heart))
        .analyze(code, inverted: true, unmeasuredBrush: true);
    expect(
      report.flags,
      containsAll([
        QrScanFlag.outline,
        QrScanFlag.concaveOutline,
        QrScanFlag.inverted,
        QrScanFlag.unmeasuredBrush,
      ]),
    );
    final circle = const QrAnalyzer(
      style: QrStyle(silhouette: QrSilhouette.circle),
    ).analyze(code);
    expect(circle.flags, isNot(contains(QrScanFlag.concaveOutline)));
  });

  test('a logo hides modules and spends error correction', () {
    final solution = solveLogo(strong, const QrLogo(width: 9, height: 9));
    expect(solution.verdict, LogoVerdict.fits);
    final report = const QrAnalyzer().analyze(strong, hidden: solution.hidden);
    expect(report.hiddenModules, greaterThan(0));
    expect(report.flags, contains(QrScanFlag.hiddenModules));
    expect(report.reason(QrScanCheck.codewords)!.value, greaterThan(0));
  });

  test('analyzes on an isolate', () async {
    final report = await const QrAnalyzer().analyzeInBackground(code);
    expect(report.score, 100);
  });
}
