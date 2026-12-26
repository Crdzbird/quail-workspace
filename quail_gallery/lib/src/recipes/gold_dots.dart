import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _gold = SolidBrush(Color(0xFFFFC107));

/// Dots in a warm palette (each dot one of four colours, ADR 0025) and
/// round gold eyes on a night background.
QuailCode goldDots(String data) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
    paletteSize: 4,
  ),
  brushes: const QuailBrushes(
    foreground: PaletteBrush([
      Color(0xFFFFC107),
      Color(0xFFFFB74D),
      Color(0xFFFB8C00),
      Color(0xFFFFE0B2),
    ]),
    fills: {
      LayerRole.finderFrame: _gold,
      LayerRole.finderBall: _gold,
      LayerRole.alignmentFrame: _gold,
      LayerRole.alignmentBall: _gold,
    },
  ),
  background: const QuailBackground(brush: SolidBrush(Color(0xFF1A1A2E))),
);
