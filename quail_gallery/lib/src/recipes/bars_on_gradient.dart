import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// White pill bars and round eyes on a purple-to-orange gradient, with a
/// logo a quarter of the code's width in the middle.
QuailCode barsOnGradient(String data, ImageProvider logo) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(
      shape: ModuleShape.barsHorizontal,
      scale: 0.8,
      radius: 0.4,
    ),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
  ),
  brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFFFFFFF))),
  background: const QuailBackground(
    brush: LinearGradientBrush(
      colors: [Color(0xFF7B1FA2), Color(0xFFD81B60), Color(0xFFF57C00)],
    ),
    cornerRadius: 3,
  ),
  logo: QuailLogo(
    image: logo,
    spec: const QrLogo.share(
      0.25,
      shape: LogoShape.roundedRect,
      cornerRadius: 0.25,
    ),
  ),
);
