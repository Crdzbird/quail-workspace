import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

void _same(Object a, Object b) {
  expect(a, b);
  expect(a.hashCode, b.hashCode);
}

void _each<T extends Object>(T base, List<T> changed) {
  for (final (i, c) in changed.indexed) {
    expect(c, isNot(base), reason: 'change $i');
  }
}

Future<void> main() async {
  await useCore();
  test('equal values are equal and hash alike', () {
    _same(const QrColor(0xFF112233), const QrColor(0xFF112233));
    _same(const QrStyle(), const QrStyle());
    _same(const EncodeOptions(), const EncodeOptions());
    _same(const QrLogo.share(0.2), const QrLogo.share(0.2));
    _same(const QrReadOptions(), const QrReadOptions());
    _same(QrReadPipeline.styled, QrReadPipeline.styled);
    _same(const QrScanPolicy(), const QrScanPolicy());
    _same(const QrHintPolicy(), const QrHintPolicy());
    _same(
      const QrExportOptions(fills: {LayerRole.data: QrColor(1)}),
      const QrExportOptions(fills: {LayerRole.data: QrColor(1)}),
    );
    _same(
      const QrLinearGradient(colors: [QrColor(1), QrColor(2)]),
      const QrLinearGradient(colors: [QrColor(1), QrColor(2)]),
    );
    _same(
      UrlContent(Uri.parse('https://a.b')),
      UrlContent(Uri.parse('https://a.b')),
    );
    final a = const QrEncoder().encode('same');
    _same(a, const QrEncoder().encode('same'));
    expect(a, isNot(const QrEncoder().encode('other')));
  });

  test('every field of a style decides equality', () {
    const eye = EyeStyle(shape: EyeShape.circle);
    const module = ModuleStyle(shape: ModuleShape.circle);
    _each(const QrStyle(), [
      const QrStyle(quietZone: 2),
      const QrStyle(data: module),
      const QrStyle(timingAsData: false),
      const QrStyle(timing: module),
      const QrStyle(finderFrame: eye),
      const QrStyle(finderBall: eye),
      const QrStyle(alignmentFrame: eye),
      const QrStyle(alignmentBall: eye),
      const QrStyle(silhouette: QrSilhouette.circle),
      const QrStyle(silhouetteFit: SilhouetteFit.seamless),
      const QrStyle(outerPadding: 1),
      const QrStyle(decorationSeed: 1),
      const QrStyle(decoration: DecorationPattern.rings),
      const QrStyle(ringBand: 2),
      const QrStyle(paletteSize: 2),
      const QrStyle(paletteSeed: 1),
      const QrStyle(pattern: QrPattern(style: QrPatternStyle.spiral)),
    ]);
  });

  test('every field of a logo and of read options decides equality', () {
    const logo = QrLogo(width: 5, height: 5);
    final art = LogoArtwork(width: 1, height: 1, cells: Uint8List(1));
    _each(logo, [
      const QrLogo(width: 6, height: 5),
      const QrLogo(width: 5, height: 6),
      const QrLogo(width: 5, height: 5, shape: LogoShape.circle),
      const QrLogo(width: 5, height: 5, cornerRadius: 1),
      const QrLogo(width: 5, height: 5, padding: 1),
      const QrLogo(width: 5, height: 5, centerX: 9),
      const QrLogo(width: 5, height: 5, centerY: 9),
      const QrLogo(width: 5, height: 5, budget: 0.25),
      const QrLogo(width: 5, height: 5, keepAlignment: false),
      logo.withArtwork(art),
      const QrLogo.share(0.2),
    ]);
    _each(const QrReadOptions(), [
      const QrReadOptions(formats: {QrFormat.linear}),
      const QrReadOptions(tryHarder: false),
      const QrReadOptions(tryRotate: false),
      const QrReadOptions(tryInvert: false),
      const QrReadOptions(tryDownscale: false),
      const QrReadOptions(isPure: true),
      const QrReadOptions(returnErrors: true),
      const QrReadOptions(downscaleThreshold: 100),
      const QrReadOptions(downscaleFactor: 2),
      const QrReadOptions(maxSymbols: 2),
      const QrReadOptions(secondChance: false),
      QrReadOptions(hidden: Uint8List(4)),
    ]);
  });
}
