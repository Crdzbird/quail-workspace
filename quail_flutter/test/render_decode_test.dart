import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';
import 'helpers/decode_styles.dart';

const _data = 'https://example.com/quail-flutter';

void main() {
  for (final MapEntry(key: name, value: style) in decodeStyles.entries) {
    testWidgets('$name renders a code that decodes', (tester) async {
      await tester.pumpWidget(frame(QuailCode(data: _data, style: style)));
      expect(await decodeCapture(tester), _data);
    });
  }

  testWidgets('gradient brushes still decode', (tester) async {
    await tester.pumpWidget(
      frame(
        const QuailCode(
          data: _data,
          brushes: QuailBrushes(
            foreground: LinearGradientBrush(
              colors: [Color(0xFF1A237E), Color(0xFF000000)],
            ),
            layers: {
              LayerRole.finderFrame: RadialGradientBrush(
                colors: [Color(0xFFB71C1C), Color(0xFF000000)],
              ),
            },
          ),
        ),
      ),
    );
    expect(await decodeCapture(tester), _data);
  });

  testWidgets('a logo fitted by the solver still decodes', (tester) async {
    final png = await tester.runAsync(
      () async => await pngOf(await solidImage(0xFFE91E63)),
    );
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          encodeOptions: const EncodeOptions(ecc: EccLevel.quartile),
          logo: QuailLogo(
            image: MemoryImage(png!),
            spec: const QrLogo(width: 7, height: 7, shape: LogoShape.circle),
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
