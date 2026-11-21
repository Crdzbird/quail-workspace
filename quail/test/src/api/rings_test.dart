import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const _text = 'https://example.com/rings';

QrStyle _rings(QrSilhouette outline, {int band = 4}) => QrStyle(
  data: const ModuleStyle(shape: ModuleShape.barsHorizontal, scale: 0.6),
  silhouette: outline,
  silhouetteFit: SilhouetteFit.seamless,
  decoration: DecorationPattern.rings,
  ringBand: band,
);

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode(_text);

  test('rings replace decoration modules and the band grows the outline', () {
    var last = 0;
    for (final band in [0, 4, 8]) {
      final g = QrRenderer(style: _rings(QrSilhouette.circle, band: band))
          .geometry(code);
      final roles = g.layers.map((l) => l.role).toSet();
      expect(roles, contains(LayerRole.decorationEdge));
      expect(roles, isNot(contains(LayerRole.decoration)));
      expect(g.width, greaterThan(last));
      last = g.width;
    }
    final square = const QrRenderer(
      style: QrStyle(decoration: DecorationPattern.rings),
    ).geometry(code);
    expect(square.outline, isNull);
    expect(
      () =>
          QrRenderer(style: _rings(QrSilhouette.circle, band: 33))
              .geometry(code),
      throwsA(isA<QuailException>()),
    );
  });

  test('ring codes read back, stay inside the envelope and analyze ok', () {
    for (final outline in [QrSilhouette.circle, QrSilhouette.heart]) {
      final style = _rings(outline);
      final g = QrRenderer(style: style).geometry(code);
      expect(const QrVerifier().verifyText(g, _text).matches, isTrue);
      expect(const QrSafeEnvelope().check(style), isEmpty);
      expect(
        QrAnalyzer(style: style).analyze(code).verdict,
        isNot(QrScanVerdict.failing),
      );
    }
  });
}
