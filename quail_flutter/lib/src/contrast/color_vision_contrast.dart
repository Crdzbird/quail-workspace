import 'dart:math' as math;

import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/contrast/contrast_guard.dart';
import 'package:quail_flutter/src/contrast/qr_color_vision.dart';
import 'package:quail_flutter/src/contrast/simulate_color_vision.dart';

/// The worst contrast ratio between [foreground] and [background] for each
/// kind of colour vision (ADR 0037), or null when a brush cannot list its
/// colours. A palette that reads for typical vision may not for all.
Map<QrColorVision, double>? colorVisionContrast(
  QrBrush foreground,
  QrBrush background,
) {
  if (foreground.colors.isEmpty || background.colors.isEmpty) {
    return null;
  }
  return {
    for (final v in QrColorVision.values)
      v: [
        for (final f in foreground.colors)
          for (final b in background.colors)
            contrastRatio(simulateColorVision(f, v), simulateColorVision(b, v)),
      ].reduce(math.min),
  };
}
