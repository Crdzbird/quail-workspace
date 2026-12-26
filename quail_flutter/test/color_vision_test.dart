import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

void main() {
  test('typical vision and greys are left as they are', () {
    const red = Color(0xFFE53935);
    expect(simulateColorVision(red, QrColorVision.typical), red);
    for (final v in QrColorVision.values) {
      final grey = simulateColorVision(const Color(0xFF808080), v);
      expect(grey.r, closeTo(grey.g, 0.02), reason: '$v');
      expect(grey.g, closeTo(grey.b, 0.02), reason: '$v');
    }
  });

  test('red darkens for protanopia, not for typical vision', () {
    const red = Color(0xFFE53935);
    final seen = simulateColorVision(red, QrColorVision.protanopia);
    expect(seen.computeLuminance(), lessThan(red.computeLuminance()));
  });

  test('a palette that reads for most can fail for some', () {
    final worst = colorVisionContrast(
      const SolidBrush(Color(0xFFD32F2F)),
      const SolidBrush(Color(0xFF101010)),
    )!;
    expect(worst.keys, QrColorVision.values);
    expect(worst[QrColorVision.typical], closeTo(3.82, 0.01));
    expect(worst[QrColorVision.protanopia], closeTo(2.71, 0.01));
    expect(
      colorVisionContrast(
        const SolidBrush(Color(0xFF000000)),
        const SolidBrush(Color(0xFFFFFFFF)),
      )!.values.every((r) => r > 19),
      isTrue,
    );
  });
}
