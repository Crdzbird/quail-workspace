import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/patterns/pattern_eyes.dart';

/// A finder look with the name the gallery shows under it.
typedef NamedEyes = (String, EyeStyle, EyeStyle);

/// An eye of [shape] with no radii.
EyeStyle eyeOf(EyeShape shape) => EyeStyle(shape: shape);

/// A leaf eye: [r] on the two corners on the diagonal to the centre.
EyeStyle leafEye(double r) =>
    EyeStyle(shape: EyeShape.rounded, radii: CornerRadii.leaf(r));

/// The ADR 0030 shapes in the pairs the read-back suite measured.
List<NamedEyes> newEyes() => [
  ('squircle / squircle', eyeOf(EyeShape.squircle), eyeOf(EyeShape.squircle)),
  ('squircle / circle', eyeOf(EyeShape.squircle), circleBall),
  ('squircle / flower', eyeOf(EyeShape.squircle), eyeOf(EyeShape.flower)),
  ('square / squircle', eyeOf(EyeShape.square), eyeOf(EyeShape.squircle)),
  ('square / flower', eyeOf(EyeShape.square), eyeOf(EyeShape.flower)),
  ('rounded 1.5 / flower', roundedFrame, eyeOf(EyeShape.flower)),
  ('square / petals', eyeOf(EyeShape.square), eyeOf(EyeShape.petals)),
  ('squircle / petals', eyeOf(EyeShape.squircle), eyeOf(EyeShape.petals)),
  ('dotted / circle', eyeOf(EyeShape.dotted), circleBall),
  ('dotted / square', eyeOf(EyeShape.dotted), eyeOf(EyeShape.square)),
];

/// Leaf frames from 1.5 to 3.5 modules with a leaf ball of 1, and one
/// without mirroring for comparison.
List<NamedEyes> leafEyes() => [
  for (final r in [1.5, 2.0, 2.5, 3.0, 3.5])
    ('leaf $r / leaf 1', leafEye(r), leafEye(1)),
  (
    'leaf 2.5, not mirrored',
    const EyeStyle(
      shape: EyeShape.rounded,
      radii: CornerRadii.leaf(2.5),
      mirror: false,
    ),
    leafEye(1),
  ),
];
