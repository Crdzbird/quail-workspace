import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';

QrStyle _with(
  QrPatternStyle style,
  QrSilhouette outline, {
  SilhouetteFit fit = SilhouetteFit.seamless,
  DecorationPattern decoration = DecorationPattern.modules,
  int ringBand = 4,
  int outerPadding = 0,
}) => QrStyle(
  pattern: QrPattern(style: style),
  finderFrame: roundedFrame,
  finderBall: circleBall,
  silhouette: outline,
  silhouetteFit: fit,
  decoration: decoration,
  ringBand: ringBand,
  outerPadding: outerPadding,
);

final QrSilhouette _rabbit = silhouetteFromPath(
  Path()
    ..addOval(const Rect.fromLTWH(0, 40, 80, 60))
    ..addOval(const Rect.fromLTWH(55, 25, 35, 30))
    ..addOval(const Rect.fromLTWH(58, 0, 9, 34))
    ..addOval(const Rect.fromLTWH(70, 0, 9, 34)),
);

/// Patterns inside outlines, figures, rings and padding, and under every
/// eye shape.
Map<String, QrStyle> patternShapeMixes() => {
  'spiral, circle': _with(QrPatternStyle.spiral, QrSilhouette.circle),
  'concentric, circle, symbol fit': _with(
    QrPatternStyle.concentric,
    QrSilhouette.circle,
    fit: SilhouetteFit.symbol,
  ),
  'rosette, heart': _with(QrPatternStyle.rosette, QrSilhouette.heart),
  'mandala, squircle': _with(QrPatternStyle.mandala, QrSilhouette.squircle()),
  'wave lines, star': _with(QrPatternStyle.waveLines, QrSilhouette.star),
  'op art, hexagon': _with(QrPatternStyle.opArt, QrSilhouette.polygon(6)),
  'halftone, shield': _with(QrPatternStyle.halftone, QrSilhouette.shield),
  'spiral, rabbit figure': _with(QrPatternStyle.spiral, _rabbit),
  'concentric, rings': _with(
    QrPatternStyle.concentric,
    QrSilhouette.circle,
    decoration: DecorationPattern.rings,
  ),
  'halftone, rings band 8': _with(
    QrPatternStyle.halftone,
    QrSilhouette.circle,
    decoration: DecorationPattern.rings,
    ringBand: 8,
  ),
  'mandala, outer padding 3': _with(
    QrPatternStyle.mandala,
    QrSilhouette.circle,
    outerPadding: 3,
  ),
  for (final eye in EyeShape.values)
    'spiral, ${eye.name} eyes': QrStyle(
      pattern: const QrPattern(style: QrPatternStyle.spiral),
      finderFrame: frameShapes.contains(eye)
          ? EyeStyle(shape: eye)
          : const EyeStyle(),
      finderBall: ballShapes.contains(eye) ? EyeStyle(shape: eye) : circleBall,
    ),
};
