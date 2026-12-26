import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/motion/effect_model.dart';

import '../helpers/capture.dart';
import '../helpers/shaders.dart';

const _data = 'https://example.com/quail-motion';

const _styles = {
  'squares': QrStyle(),
  'dots': QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9)),
  'liquid': QrStyle(data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5)),
};

void main() {
  for (final look in QrEffectLook.values) {
    for (final MapEntry(key: name, value: style) in _styles.entries) {
      testWidgets('floor $scannableFloor ${look.name} $name decodes at '
          'every phase', (tester) async {
        await loadTestShaders(tester);
        final effect = QrModuleEffect(
          order: QrEffectOrder.radial,
          look: look,
          spread: 0.4,
          floor: scannableFloor,
        );
        expect(scannableThroughout(effect), isTrue);
        for (final t in [0.0, 0.3, 0.6, 0.9]) {
          await tester.pumpWidget(
            frame(
              QuailCode(
                data: _data,
                style: style,
                motion: QuailMotion(
                  effect: effect,
                  curve: Curves.linear,
                  driver: AlwaysStoppedAnimation(t),
                ),
              ),
            ),
          );
          expect(await decodeCapture(tester), _data, reason: 't = $t');
        }
      });
    }
  }

  testWidgets('a payload morph settles on the new payload', (tester) async {
    await loadTestShaders(tester);
    Widget build(String data) => frame(
      QuailCode(
        data: data,
        motion: const QuailMotion(effect: QrModuleEffect.wave),
      ),
    );
    await tester.pumpWidget(build('https://example.com/first'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(build('https://example.com/second'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(await decodeCapture(tester), 'https://example.com/second');
  });
}
