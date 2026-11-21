import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

void main() {
  test('gradients of three colours without stops paint', () {
    const colors = [Color(0xFF7B1FA2), Color(0xFFD81B60), Color(0xFFF57C00)];
    const bounds = Rect.fromLTWH(0, 0, 100, 100);
    for (final brush in <QrBrush>[
      const LinearGradientBrush(colors: colors),
      const RadialGradientBrush(colors: colors),
      const SweepGradientBrush(colors: colors),
    ]) {
      expect(brush.toPaint(bounds).shader, isNotNull);
    }
  });
}
