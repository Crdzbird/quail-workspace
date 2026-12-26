import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// A round badge: white dashed rings around the code in a dark circle
/// (ADR 0026), round eyes and a round logo in the middle. A real QR code,
/// so any scanner that reads inverted codes opens it.
QuailCode roundBadge(String data, ImageProvider logo) => QuailCode(
  data: data,
  style: const QrStyle(
    data: ModuleStyle(
      shape: ModuleShape.barsHorizontal,
      scale: 0.6,
      radius: 0.3,
    ),
    finderFrame: EyeStyle(shape: EyeShape.circle),
    finderBall: EyeStyle(shape: EyeShape.circle),
    alignmentFrame: EyeStyle(shape: EyeShape.circle, mirror: false),
    alignmentBall: EyeStyle(shape: EyeShape.circle, mirror: false),
    silhouette: QrSilhouette.circle,
    silhouetteFit: SilhouetteFit.seamless,
    decoration: DecorationPattern.rings,
  ),
  brushes: const QuailBrushes(foreground: SolidBrush(Color(0xFFFFFFFF))),
  background: const QuailBackground(brush: SolidBrush(Color(0xFF333333))),
  logo: QuailLogo(
    image: logo,
    spec: const QrLogo.share(0.25, shape: LogoShape.circle),
  ),
);
