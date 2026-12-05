import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const _text = 'https://example.com/patterns';

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode(_text);

  test('every pattern style draws non-zero ribbons that read back', () {
    for (final style in QrPatternStyle.values) {
      final g = QrRenderer(
        style: QrStyle(
          pattern: QrPattern(
            style: style,
            pitch: style == QrPatternStyle.halftone ? 0.5 : 1 / 3,
          ),
        ),
      ).geometry(code);
      final data = g.layers.firstWhere((l) => l.role == LayerRole.data);
      expect(data.nonZero, isTrue, reason: style.name);
      expect(
        const QrVerifier().verifyText(g, _text).matches,
        isTrue,
        reason: style.name,
      );
    }
  });

  test('no pattern keeps the module shapes', () {
    final g = const QrRenderer().geometry(code);
    expect(g.layers.any((l) => l.nonZero), isFalse);
  });

  test('settings out of range are refused', () {
    for (final bad in const [
      QrPattern(style: QrPatternStyle.spiral, pitch: 0.2),
      QrPattern(style: QrPatternStyle.spiral, pitch: 1.1),
      QrPattern(style: QrPatternStyle.spiral, dark: 1.3),
      QrPattern(style: QrPatternStyle.spiral, light: -0.1),
    ]) {
      expect(
        () => QrRenderer(style: QrStyle(pattern: bad)).geometry(code),
        throwsA(isA<QuailException>()),
      );
    }
  });

  test('patterns compare by value', () {
    const a = QrPattern(style: QrPatternStyle.mandala, pitch: 0.4);
    expect(a, const QrPattern(style: QrPatternStyle.mandala, pitch: 0.4));
    expect(
      a.hashCode,
      const QrPattern(style: QrPatternStyle.mandala, pitch: 0.4).hashCode,
    );
    expect(a == const QrPattern(style: QrPatternStyle.mandala), isFalse);
  });
}
