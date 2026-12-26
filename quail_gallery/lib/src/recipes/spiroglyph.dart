import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// A spiroglyph (ADR 0029): one spiral line from the centre of a round
/// code, a hairline over light modules and wide enough to close over dark
/// ones, with rounded eyes kept solid so every scanner finds them.
QuailCode spiroglyph(String data) => QuailCode(
  data: data,
  style: const QrStyle(
    pattern: QrPattern(style: QrPatternStyle.spiral),
    finderFrame: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(
        topLeft: 1.5,
        topRight: 1.5,
        bottomRight: 1.5,
        bottomLeft: 1.5,
      ),
    ),
    finderBall: EyeStyle(shape: EyeShape.circle),
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
  ),
  brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFF1B2A49))),
  background: const QuailBackground(brush: SolidBrush(Color(0xFFF7F1E3))),
);
