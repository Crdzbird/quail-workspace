import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/motion/effect_model.dart';

const List<QrModuleEffect> _presets = [
  QrModuleEffect.fade,
  QrModuleEffect.scale,
  QrModuleEffect.ripple,
  QrModuleEffect.wave,
  QrModuleEffect.typewriter,
  QrModuleEffect(order: QrEffectOrder.random, easing: QrEffectEasing.easeOut),
];

void main() {
  test('every preset settles at full size and opacity', () {
    for (final effect in _presets) {
      for (final size in [21, 57, 177]) {
        expect(scannableWhenSettled(effect, size: size), isTrue);
      }
    }
  });

  test('delays stay in [0, 1] and start at 0 progress', () {
    for (final effect in _presets) {
      for (var y = 0; y < 25; y += 3) {
        for (var x = 0; x < 25; x += 3) {
          final d = moduleDelay(effect, x, y, 25);
          expect(d, inInclusiveRange(0, 1));
          expect(moduleProgress(effect, d, 0), 0);
          expect(moduleProgress(effect, d, 1), 1);
        }
      }
    }
  });

  test('orders follow reading, distance and direction', () {
    const reading = QrModuleEffect.typewriter;
    expect(moduleDelay(reading, 0, 0, 21), 0);
    expect(moduleDelay(reading, 20, 20, 21), 1);
    expect(
      moduleDelay(reading, 5, 2, 21),
      lessThan(moduleDelay(reading, 0, 3, 21)),
    );
    const ripple = QrModuleEffect.ripple;
    expect(moduleDelay(ripple, 10, 10, 21), lessThan(0.05));
    expect(moduleDelay(ripple, 0, 0, 21), greaterThan(0.9));
    const corner = QrModuleEffect(
      order: QrEffectOrder.radial,
      focus: Alignment.topLeft,
    );
    expect(moduleDelay(corner, 0, 0, 21), lessThan(0.05));
    const wave = QrModuleEffect.wave;
    expect(moduleDelay(wave, 0, 0, 21), lessThan(0.05));
    expect(moduleDelay(wave, 20, 20, 21), greaterThan(0.95));
    const flat = QrModuleEffect(
      order: QrEffectOrder.linear,
      direction: Alignment.center,
    );
    expect(moduleDelay(flat, 7, 3, 21), 0);
  });

  test('easings and looks', () {
    const linear = QrModuleEffect(easing: QrEffectEasing.linear);
    expect(moduleProgress(linear, 0, 0.25), 0.25);
    expect(moduleProgress(QrModuleEffect.fade, 0, 0.25), lessThan(0.25));
    const out = QrModuleEffect(easing: QrEffectEasing.easeOut);
    expect(moduleProgress(out, 0, 0.25), greaterThan(0.25));
    const floor = QrModuleEffect(look: QrEffectLook.fadeScale, floor: 0.8);
    expect(moduleLook(floor, 0), (alpha: 0.8, scale: 0.8));
    expect(moduleLook(QrModuleEffect.scale, 0.5), (alpha: 1.0, scale: 0.5));
    expect(moduleLook(QrModuleEffect.fade, 0.5), (alpha: 0.5, scale: 1.0));
    expect(scannableThroughout(floor), isTrue);
    expect(scannableThroughout(QrModuleEffect.ripple), isFalse);
  });

  test('values compare by content', () {
    expect(
      QrModuleEffect(spread: 0.5 + 0.0 * DateTime.now().millisecond),
      const QrModuleEffect(spread: 0.5),
    );
    expect(
      const QrModuleEffect(spread: 0.5).hashCode,
      const QrModuleEffect(spread: 0.5).hashCode,
    );
    expect(QrModuleEffect.ripple == QrModuleEffect.wave, isFalse);
    const a = QuailMotion(duration: Duration(milliseconds: 1 + 0 * 1));
    expect(a, const QuailMotion(duration: Duration(milliseconds: 1)));
    expect(
      a.hashCode,
      const QuailMotion(duration: Duration(milliseconds: 1)).hashCode,
    );
    expect(
      QrContrastGuard(threshold: 4 + 0.0 * DateTime.now().millisecond),
      const QrContrastGuard(threshold: 4),
    );
    expect(const QrContrastGuard().hashCode, const QrContrastGuard().hashCode);
  });
}
