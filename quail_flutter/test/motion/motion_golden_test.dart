@Tags(['golden'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import '../helpers/capture.dart';
import '../helpers/shaders.dart';

const _data = 'https://example.com/goldens/motion';

const Map<String, (QrModuleEffect, QrStyle)> _reveals = {
  'ripple_squares': (QrModuleEffect.ripple, QrStyle()),
  'wave_dots': (
    QrModuleEffect.wave,
    QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9)),
  ),
  'typewriter_rounded': (
    QrModuleEffect.typewriter,
    QrStyle(data: ModuleStyle(shape: ModuleShape.rounded, radius: 0.3)),
  ),
  'ripple_liquid_mask': (
    QrModuleEffect.ripple,
    QrStyle(data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5)),
  ),
};

Future<void> _golden(String name) => expectLater(
  find.byKey(const Key('capture')),
  matchesGoldenFile('../goldens/motion_$name.png'),
);

void main() {
  for (final MapEntry(key: name, value: (effect, style)) in _reveals.entries) {
    testWidgets('golden reveal $name', (tester) async {
      await loadTestShaders(tester);
      await tester.pumpWidget(
        frame(
          QuailCode(
            data: _data,
            style: style,
            motion: QuailMotion(
              effect: effect,
              curve: Curves.linear,
              driver: const AlwaysStoppedAnimation(0.5),
            ),
          ),
          size: 320,
        ),
      );
      await _golden(name);
    });
  }

  testWidgets('golden morph of payload, shape and colour', (tester) async {
    await loadTestShaders(tester);
    Widget build(String data, ModuleShape shape, Color color) => frame(
      QuailCode(
        data: data,
        style: QrStyle(data: ModuleStyle(shape: shape, scale: 0.85)),
        brushes: QuailBrushes(foreground: SolidBrush(color)),
        motion: const QuailMotion(
          effect: QrModuleEffect.ripple,
          curve: Curves.linear,
        ),
      ),
      size: 320,
    );
    await tester.pumpWidget(
      build('$_data/a', ModuleShape.square, const Color(0xFF000000)),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      build('$_data/b', ModuleShape.circle, const Color(0xFF6A1B9A)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await _golden('morph');
  });
}
