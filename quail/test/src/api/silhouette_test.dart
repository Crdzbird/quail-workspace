import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode('outline');

  test('built-in and preset outlines build with an outline layer', () {
    final plain = const QrRenderer().geometry(code);
    expect(plain.outline, isNull);
    for (final shape in [
      QrSilhouette.circle,
      QrSilhouette.roundedSquare(0.5),
      QrSilhouette.squircle(6),
      QrSilhouette.polygon(8, rotation: 0.3),
      QrSilhouette.heart,
      QrSilhouette.star,
      QrSilhouette.shield,
      QrSilhouette.speechBubble,
    ]) {
      final g = QrRenderer(style: QrStyle(silhouette: shape)).geometry(code);
      expect(g.outline?.role, LayerRole.outline);
      expect(g.layers.map((l) => l.role), isNot(contains(LayerRole.outline)));
      expect(g.width, greaterThanOrEqualTo(plain.width));
    }
  });

  test('the symbol fit is tighter and outer padding grows the canvas', () {
    QrGeometry build(QrStyle s) => QrRenderer(style: s).geometry(code);
    final tight = build(const QrStyle(silhouette: QrSilhouette.circle));
    final loose = build(
      const QrStyle(
        silhouette: QrSilhouette.circle,
        silhouetteFit: SilhouetteFit.quietZone,
      ),
    );
    expect(tight.width, lessThan(loose.width));
    final padded = build(const QrStyle(outerPadding: 3));
    expect(padded.width, build(const QrStyle()).width + 6 * 1024);
    expect(padded.outline, isNotNull);
  });

  test('custom outlines are checked and can be fitted', () {
    final fitted = QrSilhouette.custom(const [
      (10, 10),
      (30, 10),
      (20, 40),
    ], fit: true);
    expect(fitted.points.first, greaterThan(0));
    expect(fitted.points.reduce((a, b) => a > b ? a : b), 65536);
    expect(
      () => QrSilhouette.custom(const [(0, 0), (1, 0)]),
      throwsArgumentError,
    );
    expect(
      () => QrSilhouette.custom(const [(0, 0), (2, 0), (0, 1)]),
      throwsArgumentError,
    );
    expect(() => QrSilhouette.squircle(5), throwsArgumentError);
    expect(() => QrSilhouette.polygon(2), throwsArgumentError);
    final corner = QrSilhouette.custom(const [(0, 0), (0.1, 0), (0, 0.1)]);
    final centred = corner.withPlacement(SilhouettePlacement.center);
    expect(
      () => QrRenderer(style: QrStyle(silhouette: centred)).geometry(code),
      throwsA(isA<QuailException>()),
    );
    expect(
      QrRenderer(style: QrStyle(silhouette: corner)).geometry(code).outline,
      isNotNull,
    );
  });

  test('outlines compare by value', () {
    final four = QrSilhouette.squircle(8);
    expect(QrSilhouette.squircle(8), four);
    expect(QrSilhouette.squircle(8).hashCode, four.hashCode);
    expect(QrSilhouette.squircle() == four, isFalse);
    expect(QrSilhouette.heart == QrSilhouette.star, isFalse);
    expect(QrSilhouette.roundedSquare(2).param, 1000);
    expect(QrSilhouette.circle == QrSilhouette.square, isFalse);
  });

  test('exports fill the outline unless asked for the rectangle', () {
    final g = const QrRenderer(style: QrStyle(silhouette: QrSilhouette.circle))
        .geometry(code);
    final outline = g.toSvg();
    final rect = g.toSvg(
      const QrExportOptions(backgroundShape: QrBackgroundShape.rectangle),
    );
    expect(outline, isNot(rect));
    expect(g.toPdf(), isNotEmpty);
  });
}
