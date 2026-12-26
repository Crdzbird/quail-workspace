@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

const _data = 'https://example.com/goldens';

final Map<String, QuailCode Function(MemoryImage logo)> _cases = {
  'default': (_) => const QuailCode(data: _data),
  'liquid_gradient_circle_eyes': (_) => const QuailCode(
    data: _data,
    style: QrStyle(
      data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
      finderFrame: EyeStyle(shape: EyeShape.circle),
      finderBall: EyeStyle(shape: EyeShape.circle),
    ),
    brushes: QuailBrushes(
      foreground: LinearGradientBrush(
        colors: [Color(0xFF283593), Color(0xFF6A1B9A)],
      ),
    ),
  ),
  'dots_leaf_logo': (logo) => QuailCode(
    data: _data,
    encodeOptions: const EncodeOptions(ecc: EccLevel.quartile),
    style: const QrStyle(
      data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
      finderFrame: EyeStyle(
        shape: EyeShape.rounded,
        radii: CornerRadii(topLeft: 2, bottomRight: 2),
      ),
      finderBall: EyeStyle(
        shape: EyeShape.rounded,
        radii: CornerRadii(topLeft: 1, bottomRight: 1),
      ),
    ),
    logo: QuailLogo(
      image: logo,
      spec: const QrLogo(
        width: 7,
        height: 7,
        shape: LogoShape.roundedRect,
        cornerRadius: 2,
      ),
    ),
  ),
  'silhouette_rounded_background': (_) => const QuailCode(
    data: _data,
    style: QrStyle(
      data: ModuleStyle(shape: ModuleShape.connected, radius: 0.5),
      silhouette: QrSilhouette.circle,
    ),
    background: QuailBackground(
      brush: RadialGradientBrush(
        colors: [Color(0xFFFFFFFF), Color(0xFFE0F2F1)],
      ),
      cornerRadius: 6,
    ),
  ),
};

void main() {
  for (final MapEntry(key: name, value: build) in _cases.entries) {
    testWidgets('golden $name', (tester) async {
      final png = await tester.runAsync(
        () async => await pngOf(await solidImage(0xFFF57C00)),
      );
      await tester.pumpWidget(frame(build(MemoryImage(png!)), size: 320));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      await expectLater(
        find.byKey(const Key('capture')),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
