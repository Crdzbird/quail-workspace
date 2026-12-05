import 'package:quail/quail.dart';

/// Bar, chain, ring, pattern, eye and palette styles shared with the C++
/// goldens (ADR 0025, 0026, 0029, 0030).
final Map<String, QrStyle> linkedStyles = {
  for (final (name, shape) in [
    ('bars-horizontal', ModuleShape.barsHorizontal),
    ('bars-vertical', ModuleShape.barsVertical),
    ('chain', ModuleShape.chain),
    ('chain-full', ModuleShape.chainFull),
  ])
    name: QrStyle(data: ModuleStyle(shape: shape, scale: 0.75)),
  for (final (name, outline) in [
    ('rings-circle', QrSilhouette.circle),
    ('rings-heart', QrSilhouette.heart),
  ])
    name: QrStyle(
      data: const ModuleStyle(shape: ModuleShape.barsHorizontal, scale: 0.75),
      silhouette: outline,
      silhouetteFit: SilhouetteFit.seamless,
      decoration: DecorationPattern.rings,
    ),
  for (final (i, name) in [
    'spiral',
    'concentric',
    'wave-lines',
    'rosette',
    'mandala',
    'op-art',
    'halftone',
  ].indexed)
    'pattern-$name': QrStyle(
      pattern: QrPattern(
        style: QrPatternStyle.values[i],
        pitch: i == 6 ? 0.5 : 0.25,
        light: 0.125,
        dark: 1,
        patternedFinders: i == 0,
      ),
    ),
  for (final (name, frame, ball) in [
    ('squircle', EyeShape.squircle, EyeShape.squircle),
    ('flower', EyeShape.square, EyeShape.flower),
    ('petals', EyeShape.square, EyeShape.petals),
    ('dotted', EyeShape.dotted, EyeShape.circle),
  ])
    'eyes-$name': QrStyle(
      finderFrame: EyeStyle(shape: frame),
      finderBall: EyeStyle(shape: ball),
      alignmentFrame: EyeStyle(shape: frame),
      alignmentBall: EyeStyle(shape: ball),
    ),
  'eyes-leaf': const QrStyle(
    finderFrame: EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii.leaf(2.5),
    ),
    finderBall: EyeStyle(shape: EyeShape.rounded, radii: CornerRadii.leaf(1)),
  ),
  'palette-dots': const QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.75),
    paletteSize: 4,
    paletteSeed: 3,
  ),
};
