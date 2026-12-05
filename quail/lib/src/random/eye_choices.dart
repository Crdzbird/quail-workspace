import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/qr_random_safety.dart';

bool _safe(QrRandomOptions o) => o.safety == QrRandomSafety.scannable;

const Set<EyeShape> _ballOnly = {
  EyeShape.diamond,
  EyeShape.flower,
  EyeShape.petals,
};

/// Finder frame shapes: square, rounded or squircle inside the envelope;
/// never a shape only a ball can take.
List<EyeShape> frameChoices(QrRandomOptions o) => [
  for (final s
      in o.eyeFrames ??
          (_safe(o)
              ? const [EyeShape.square, EyeShape.rounded, EyeShape.squircle]
              : EyeShape.values))
    if (!_ballOnly.contains(s)) s,
];

/// Finder ball shapes: square, rounded, circle or squircle inside the
/// envelope; never a dotted ring, which only a frame can be.
List<EyeShape> ballChoices(QrRandomOptions o) => [
  for (final s
      in o.eyeBalls ??
          (_safe(o)
              ? const [
                  EyeShape.square,
                  EyeShape.rounded,
                  EyeShape.circle,
                  EyeShape.squircle,
                ]
              : EyeShape.values))
    if (s != EyeShape.dotted) s,
];

/// Largest eye corner radius in modules: 1.5 inside the envelope.
double maxEyeRadius(QrRandomOptions o) => _safe(o) ? 1.5 : 3;
