import 'dart:ui';

import 'package:quail_flutter/src/contrast/contrast_guard.dart';

/// [color] moved toward black on a light [background], or toward white on a
/// dark one, just far enough to reach a contrast ratio of [minimum] (WCAG,
/// at most 21; 4.5 by default, above the safe envelope's 3). A colour that
/// already reaches it comes back unchanged, so its hue stays as close as the
/// ratio allows (ADR 0033).
Color fixContrast(Color color, Color background, {double minimum = 4.5}) {
  if (contrastRatio(color, background) >= minimum) {
    return color;
  }
  final target = background.computeLuminance() > 0.18
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  var low = 0.0;
  var high = 1.0;
  for (var i = 0; i < 24; i++) {
    final mid = (low + high) / 2;
    final mixed = Color.lerp(color, target, mid)!;
    if (contrastRatio(mixed, background) >= minimum) {
      high = mid;
    } else {
      low = mid;
    }
  }
  return Color.lerp(color, target, high)!;
}
