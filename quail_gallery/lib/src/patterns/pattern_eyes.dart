import 'package:quail_flutter/quail_flutter.dart';

/// A rounded finder frame with every corner at 1.5 modules, the widest
/// the safe envelope allows.
const roundedFrame = EyeStyle(
  shape: EyeShape.rounded,
  radii: CornerRadii(
    topLeft: 1.5,
    topRight: 1.5,
    bottomRight: 1.5,
    bottomLeft: 1.5,
  ),
);

/// A round finder ball.
const circleBall = EyeStyle(shape: EyeShape.circle);

/// The size of a code on the pattern pages, wide enough to see the lines.
const double patternTile = 220;

/// The shapes a finder frame can take: all but the ball-only ones.
final List<EyeShape> frameShapes = [
  for (final s in EyeShape.values)
    if (s != EyeShape.diamond && s != EyeShape.flower && s != EyeShape.petals)
      s,
];

/// The shapes a finder ball can take: all but the dotted ring.
final List<EyeShape> ballShapes = [
  for (final s in EyeShape.values)
    if (s != EyeShape.dotted) s,
];
