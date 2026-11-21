import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Chain modules with a purple-to-crimson gradient and rounded eyes whose
/// inner corner stays sharp.
QuailCode purpleChain(String data) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(shape: ModuleShape.chain, scale: 0.6),
    finderFrame: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(topLeft: 1.5, topRight: 1.5, bottomLeft: 1.5),
    ),
    finderBall: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii(
        topLeft: 0.75,
        topRight: 0.75,
        bottomRight: 0.75,
        bottomLeft: 0.75,
      ),
    ),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
  ),
  brushes: const QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF4A148C), Color(0xFFC2185B)],
    ),
  ),
);
