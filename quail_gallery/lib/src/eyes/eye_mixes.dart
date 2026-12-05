import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/eyes/eye_samples.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';

/// New eyes with patterns, outlines, decoration and colours.
List<(String, QrStyle, QuailBrushes)> eyeMixes() => [
  (
    'squircle eyes, spiral, circle',
    QrStyle(
      pattern: const QrPattern(style: QrPatternStyle.spiral),
      finderFrame: eyeOf(EyeShape.squircle),
      finderBall: eyeOf(EyeShape.squircle),
      silhouette: QrSilhouette.circle,
      silhouetteFit: SilhouetteFit.seamless,
    ),
    const QuailBrushes(),
  ),
  (
    'flower balls, mandala, heart',
    QrStyle(
      pattern: const QrPattern(style: QrPatternStyle.mandala),
      finderFrame: roundedFrame,
      finderBall: eyeOf(EyeShape.flower),
      silhouette: QrSilhouette.heart,
      silhouetteFit: SilhouetteFit.seamless,
    ),
    const QuailBrushes(foreground: SolidBrush(Color(0xFF6A1B9A))),
  ),
  (
    'dotted frames, halftone, rings',
    QrStyle(
      pattern: const QrPattern(style: QrPatternStyle.halftone),
      finderFrame: eyeOf(EyeShape.dotted),
      finderBall: circleBall,
      silhouette: QrSilhouette.circle,
      silhouetteFit: SilhouetteFit.seamless,
      decoration: DecorationPattern.rings,
    ),
    const QuailBrushes(foreground: SolidBrush(Color(0xFF00695C))),
  ),
  (
    'leaf eyes in their own colours',
    QrStyle(
      data: const ModuleStyle(shape: ModuleShape.circle, scale: 0.85),
      finderFrame: leafEye(2.5),
      finderBall: leafEye(1),
    ),
    const QuailBrushes(
      layers: {
        LayerRole.finderFrame: SolidBrush(Color(0xFFC62828)),
        LayerRole.finderBall: SolidBrush(Color(0xFF283593)),
      },
    ),
  ),
  (
    'petals, liquid modules, gradient',
    QrStyle(
      data: const ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
      finderFrame: eyeOf(EyeShape.squircle),
      finderBall: eyeOf(EyeShape.petals),
    ),
    const QuailBrushes(
      foreground: LinearGradientBrush(
        colors: [Color(0xFF283593), Color(0xFFC2185B)],
      ),
    ),
  ),
];
