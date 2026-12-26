import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/read_raster.dart';

const _text = 'https://example.com/fix';

const _risky = <String, QrStyle>{
  'thin dots': QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.5),
  ),
  'thin bars': QrStyle(
    data: ModuleStyle(shape: ModuleShape.barsHorizontal, scale: 0.3),
  ),
  'wide chain': QrStyle(
    data: ModuleStyle(shape: ModuleShape.chain, scale: 0.95),
  ),
  'dotted frame': QrStyle(finderFrame: EyeStyle(shape: EyeShape.dotted)),
  'flower ball': QrStyle(finderBall: EyeStyle(shape: EyeShape.flower)),
  'round frame': QrStyle(
    finderFrame: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(topLeft: 3, topRight: 3, bottomRight: 3),
    ),
  ),
  'no quiet zone': QrStyle(quietZone: 0),
  'faint pattern': QrStyle(
    pattern: QrPattern(style: QrPatternStyle.spiral, light: 0.5, dark: 0.6),
  ),
  'alignment as data': QrStyle(
    alignmentFrame: EyeStyle(shape: EyeShape.asData),
  ),
};

Future<void> main() async {
  await useCore();
  final code = const QrEncoder(
    options: EncodeOptions(ecc: EccLevel.high, minVersion: 7),
  ).encode(_text);
  final fixer = QrStyleFixer(code: code);

  for (final MapEntry(key: name, value: style) in _risky.entries) {
    test('$name is fixed, changes one part and reads', () {
      expect(QrSafeEnvelope(code: code).check(style), isNotEmpty);
      final fix = fixer.fix(style);
      expect(fix.inside, isTrue, reason: '${fix.remaining}');
      expect(fix.changes, isNotEmpty);
      expect(fix.changes.first.description, isNot(contains(';')));
      final geometry = QrRenderer(style: fix.style).geometry(code);
      expect(readRaster(geometry.rasterize(6)), _text);
      final report = const QrAnalyzer().analyze(code, geometry: geometry);
      expect(report.verdict, QrScanVerdict.ok, reason: '${report.problems}');
    });
  }

  test('a style inside the envelope is left alone', () {
    const style = QrStyle(data: ModuleStyle(shape: ModuleShape.circle));
    final fix = fixer.fix(style);
    expect(fix.style, style);
    expect(fix.changes, isEmpty);
    expect(fix.inside, isTrue);
  });

  test('a logo past its budget shrinks until it fits', () {
    const logo = QrLogo(width: 21, height: 21, budget: 1);
    final fix = fixer.fix(const QrStyle(), logo: logo);
    expect(fix.inside, isTrue);
    expect(fix.logo!.width, lessThan(logo.width));
    expect(fix.logo!.budget, 0.5);
    expect(fix.changes.single.reason, QrEnvelopeViolation.logo);
    expect(solveLogo(code, fix.logo!).fits, isTrue);
  });

  test('several bounds at once are all fixed', () {
    const style = QrStyle(
      quietZone: 1,
      data: ModuleStyle(shape: ModuleShape.diamond, scale: 0.4),
      finderBall: EyeStyle(shape: EyeShape.petals),
    );
    final fix = fixer.fix(style);
    expect(fix.inside, isTrue);
    expect(fix.changes.map((c) => c.reason), [
      QrEnvelopeViolation.dataShape,
      QrEnvelopeViolation.finderShape,
      QrEnvelopeViolation.quietZone,
      QrEnvelopeViolation.dataShape,
    ]);
    expect(fix.changes.last.description, endsWith('for ink'));
    expect(fix.style.data.shape, ModuleShape.diamond);
    expect(fix.style.data.scale, greaterThan(0.8));
  });
}
