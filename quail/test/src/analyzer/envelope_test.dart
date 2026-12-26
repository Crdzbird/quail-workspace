import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final code = const QrEncoder(
    options: EncodeOptions(ecc: EccLevel.high, minVersion: 10),
  ).encode('https://example.com/envelope');

  test('the default style is inside', () {
    expect(const QrSafeEnvelope().check(const QrStyle()), isEmpty);
  });

  test('styles outside report why', () {
    const envelope = QrSafeEnvelope();
    expect(
      envelope.check(
        const QrStyle(finderBall: EyeStyle(shape: EyeShape.diamond)),
      ),
      [QrEnvelopeViolation.finderShape],
    );
    expect(
      envelope.check(
        const QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: .7)),
      ),
      [QrEnvelopeViolation.dataShape],
    );
    expect(envelope.check(const QrStyle(quietZone: 1)), [
      QrEnvelopeViolation.quietZone,
    ]);
  });

  test('contrast and module size bounds match the analyzer', () {
    const style = QrStyle();
    expect(
      const QrSafeEnvelope(contrast: 3, modulePixels: 3).check(style),
      isEmpty,
    );
    expect(
      const QrSafeEnvelope(contrast: 2.99, modulePixels: 2.99).check(style),
      [QrEnvelopeViolation.contrast, QrEnvelopeViolation.modulePixels],
    );
    expect(
      const QrSafeEnvelope(inverted: true, unmeasuredBrush: true).check(style),
      [QrEnvelopeViolation.inverted, QrEnvelopeViolation.unmeasuredBrush],
    );
  });

  test('a logo inside the budget is inside, a larger one is not', () {
    const small = QrLogo(width: 7, height: 7);
    expect(
      QrSafeEnvelope(code: code, logo: small).check(const QrStyle()),
      isEmpty,
    );
    const large = QrLogo(width: 21, height: 21, budget: 1);
    expect(QrSafeEnvelope(code: code, logo: large).check(const QrStyle()), [
      QrEnvelopeViolation.logo,
    ]);
    expect(
      () => const QrSafeEnvelope(logo: small).check(const QrStyle()),
      throwsArgumentError,
    );
  });

  test('debug builds report a style outside once', () {
    final seen = <List<QrEnvelopeViolation>>[];
    final saved = Quail.onEnvelopeWarning;
    addTearDown(() => Quail.onEnvelopeWarning = saved);
    Quail.onEnvelopeWarning = (_, violations) => seen.add(violations);
    const renderer = QrRenderer(style: QrStyle(quietZone: 1, outerPadding: 3));
    renderer
      ..geometry(code)
      ..geometry(code);
    const QrRenderer().geometry(code);
    expect(seen, [
      [QrEnvelopeViolation.quietZone],
    ]);
  });
}
