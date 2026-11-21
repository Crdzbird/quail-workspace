import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _gold = SolidBrush(Color(0xFFFFC107));

/// Gold-to-orange dots and round gold eyes on a night background. Per-dot
/// palette colours come with ADR 0025 part B; a radial gradient stands in.
QuailCode goldDots(String data) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
  ),
  brushes: const QuailBrushes(
    foreground: RadialGradientBrush(
      colors: [Color(0xFFFFE082), Color(0xFFFFB300), Color(0xFFEF6C00)],
      radius: 0.8,
    ),
    layers: {
      LayerRole.finderFrame: _gold,
      LayerRole.finderBall: _gold,
      LayerRole.alignmentFrame: _gold,
      LayerRole.alignmentBall: _gold,
    },
  ),
  background: const QrBackground(brush: SolidBrush(Color(0xFF1A1A2E))),
);
