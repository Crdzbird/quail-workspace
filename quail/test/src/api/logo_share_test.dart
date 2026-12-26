import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();

  test('a share logo resolves to modules on the code it sits on', () {
    const logo = QrLogo.share(0.25, aspect: 0.5, cornerRadius: 0.2);
    final sized = logo.forSymbol(57);
    expect(sized.share, isNull);
    expect(sized.width, 14);
    expect(sized.height, 8);
    expect(sized.cornerRadius, closeTo(14 * 0.2, 1e-9));
    expect(sized.centerX, isNull);
    const modules = QrLogo(width: 5, height: 5);
    expect(modules.forSymbol(57), same(modules));
    expect(() => const QrLogo.share(0).forSymbol(21), throwsArgumentError);
  });

  test('a share logo snaps so its padded box ends on module edges', () {
    for (final size in [25, 37, 41, 57, 97]) {
      for (final share in [0.12, 0.2, 0.27, 0.33]) {
        for (final padding in [0.0, 0.5, 1.0]) {
          final sized = QrLogo.share(share, padding: padding).forSymbol(size);
          final edge = (size - sized.width - 2 * padding) / 2;
          expect(edge, closeTo(edge.roundToDouble(), 1e-9));
          expect((sized.width - share * size).abs(), lessThanOrEqualTo(1));
        }
      }
    }
  });

  test('the solver and the envelope size a share logo by the code', () {
    QrCode at(int version) => QrEncoder(
      options: EncodeOptions(ecc: EccLevel.high, minVersion: version),
    ).encode('https://example.com/logo/share');
    const logo = QrLogo.share(0.25);
    expect(solveLogo(at(3), logo).fits, isFalse);
    expect(solveLogo(at(6), logo).fits, isTrue);
    expect(
      QrSafeEnvelope(code: at(6), logo: logo).check(const QrStyle()),
      isEmpty,
    );
    expect(QrSafeEnvelope(code: at(3), logo: logo).check(const QrStyle()), [
      QrEnvelopeViolation.logo,
    ]);
  });
}
