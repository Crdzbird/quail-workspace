import 'dart:math' as math;
import 'dart:ui';

import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/contrast/contrast_report.dart';

/// WCAG 2 contrast ratio between two colours (1 to 21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Worst contrast between any colour of [foreground] and of [background],
/// or null when either brush cannot list its colours (images, shaders).
QrContrastReport? brushContrast(
  QrBrush foreground,
  QrBrush background, {
  double threshold = 3,
}) {
  if (foreground.colors.isEmpty || background.colors.isEmpty) {
    return null;
  }
  var worst = double.infinity;
  for (final f in foreground.colors) {
    for (final b in background.colors) {
      worst = math.min(worst, contrastRatio(f, b));
    }
  }
  return QrContrastReport(ratio: worst, threshold: threshold);
}
