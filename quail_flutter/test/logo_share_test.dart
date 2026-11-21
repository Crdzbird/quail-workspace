import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

const _data = 'https://example.com/logo/share';

void main() {
  test('a share logo grows the code until it fits at its share', () {
    final plain = buildScene(data: _data);
    for (final share in [0.15, 0.2, 0.25, 0.3]) {
      final scene = buildScene(
        data: _data,
        logo: QrLogo.share(share, shape: LogoShape.circle),
      );
      final width = scene.logoRect!.width / 1024;
      expect(width, closeTo(share * scene.code.size, 1e-6), reason: '$share');
      expect(scene.code.version, greaterThanOrEqualTo(plain.code.version));
    }
  });

  test('a share no version holds shrinks on the closest code', () {
    final scene = buildScene(data: _data, logo: const QrLogo.share(0.6));
    expect(scene.logoRect, isNotNull);
    expect(scene.logoRect!.width / 1024, lessThan(0.6 * scene.code.size));
    expect(
      () => buildScene(data: _data, logo: const QrLogo.share(1.5)),
      throwsArgumentError,
    );
  });

  testWidgets('a quarter-width logo still decodes', (tester) async {
    final png = await tester.runAsync(
      () async => await pngOf(await solidImage(0xFFE91E63)),
    );
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          logo: QuailLogo(
            image: MemoryImage(png!),
            spec: const QrLogo.share(0.25, shape: LogoShape.roundedRect),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(await decodeCapture(tester), _data);
  });
}
