import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();

  test('pinned parts never change across seeds', () {
    const gold = QrColor(0xFF7A5200);
    final options = QrRandomOptions(
      moduleShapes: const [ModuleShape.chain],
      eyeFrames: const [EyeShape.rounded],
      outlines: [QrSilhouette.heart],
      decorations: const [DecorationPattern.rings],
      colors: const QrRandomColors(
        modes: [QrFillMode.solid],
        fills: [gold],
        background: QrColor.white,
      ),
    );
    for (var s = 0; s < 12; s++) {
      final look = QrRandomizer(options: options).look('pins $s', seed: s);
      expect(look.style.data.shape, ModuleShape.chain);
      expect(look.style.finderFrame.shape, EyeShape.rounded);
      expect(look.style.silhouette, QrSilhouette.heart);
      expect(look.style.decoration, DecorationPattern.rings);
      expect(look.colors.fills.single.argb, gold.argb);
      expect(look.colors.background.argb, QrColor.white.argb);
    }
  });

  test('hue ranges and the logo share range are respected', () {
    const options = QrRandomOptions(
      colors: QrRandomColors(hues: (from: 200, to: 240)),
      logoShare: (min: 0.2, max: 0.2),
      logoShapes: [LogoShape.circle],
    );
    final look = const QrRandomizer(options: options)
        .look('hues', seed: 3, logo: true);
    expect(look.logo?.share, 0.2);
    expect(look.logo?.shape, LogoShape.circle);
    final fill = look.colors.fills.first;
    expect(fill.b, greaterThanOrEqualTo(fill.r));
  });

  test('anything rolls once and reports, scannable re-rolls', () {
    const anything = QrRandomOptions(safety: QrRandomSafety.anything);
    var outside = 0;
    var inverted = 0;
    for (var s = 0; s < 40; s++) {
      final look = const QrRandomizer(options: anything)
          .look('any $s', seed: s);
      expect(look.seed, s);
      outside += look.inside ? 0 : 1;
      inverted += look.colors.inverted ? 1 : 0;
    }
    expect(outside, greaterThan(0));
    expect(inverted, greaterThan(0));
  });
}
