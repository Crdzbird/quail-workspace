import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/lab/lab_colours.dart';
import 'package:quail_gallery/src/lab/lab_model.dart';

/// The outlines the lab offers, by name.
final Map<String, QrSilhouette> labOutlines = {
  'square': QrSilhouette.square,
  'circle': QrSilhouette.circle,
  'squircle': QrSilhouette.squircle(),
  'hexagon': QrSilhouette.polygon(6),
  'heart': QrSilhouette.heart,
  'star': QrSilhouette.star,
  'shield': QrSilhouette.shield,
  'speech bubble': QrSilhouette.speechBubble,
};

/// The four colours of [LabColours.palette].
const labPalette = [
  Color(0xFFD84315),
  Color(0xFFAD1457),
  Color(0xFF6A1B9A),
  Color(0xFF1565C0),
];

/// The style the lab's settings describe.
QrStyle labStyle(LabModel m) => QrStyle(
  pattern: m.style == null
      ? null
      : QrPattern(
          style: m.style!,
          pitch: m.pitch,
          light: m.light,
          dark: m.dark,
          patternedFinders: m.patternedFinders,
        ),
  data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
  finderFrame: EyeStyle(
    shape: m.frame,
    radii: CornerRadii(
      topLeft: m.frameRadius,
      topRight: m.frameRadius,
      bottomRight: m.frameRadius,
      bottomLeft: m.frameRadius,
    ),
  ),
  finderBall: EyeStyle(shape: m.ball),
  silhouette: labOutlines[m.outline]!,
  silhouetteFit: m.fit,
  decoration: m.decoration,
  ringBand: m.ringBand,
  paletteSize: m.colours == LabColours.palette ? labPalette.length : 0,
);

/// The brushes for [colours].
QuailBrushes labBrushes(LabColours colours) => switch (colours) {
  LabColours.solid => const QuailBrushes(
    foreground: SolidBrush(Color(0xFF1A237E)),
  ),
  LabColours.gradient => const QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF283593), Color(0xFFC2185B)],
    ),
  ),
  LabColours.palette => const QuailBrushes(
    foreground: PaletteBrush(labPalette),
  ),
  LabColours.darkPage => const QuailBrushes(
    foreground: SolidBrush(Color(0xFFFFFFFF)),
  ),
};

/// The code the lab's settings describe.
QuailCode labCode(LabModel m, String data) => QuailCode(
  data: data,
  style: labStyle(m),
  brushes: labBrushes(m.colours),
  background: QuailBackground(
    brush: SolidBrush(
      m.colours == LabColours.darkPage
          ? const Color(0xFF212121)
          : const Color(0xFFFFFFFF),
    ),
  ),
  logo: m.logo
      ? const QuailLogo(
          image: AssetImage('assets/logo.png'),
          spec: QrLogo.share(0.2, shape: LogoShape.circle),
        )
      : null,
);
