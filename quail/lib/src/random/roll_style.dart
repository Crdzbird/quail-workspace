import 'package:quail/src/api/corner_radii.dart';
import 'package:quail/src/api/eye_shape.dart';
import 'package:quail/src/api/eye_style.dart';
import 'package:quail/src/api/module_style.dart';
import 'package:quail/src/api/qr_pattern.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/random/eye_choices.dart';
import 'package:quail/src/random/mix32.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/random_choices.dart';

int _steps(double min, double max, double by) => ((max - min) / by).round();

CornerRadii _radii(Mix32 rng, double max) {
  final r = rng.step(0.5, max, _steps(0.5, max, 0.25));
  return switch (rng.below(3)) {
    0 => CornerRadii(topLeft: r, topRight: r, bottomRight: r, bottomLeft: r),
    1 => CornerRadii(topLeft: r, bottomRight: r),
    _ => CornerRadii(topLeft: r, topRight: r, bottomLeft: r),
  };
}

EyeStyle _eye(Mix32 rng, EyeShape shape, double max, {bool mirror = true}) =>
    EyeStyle(
      shape: shape,
      radii: shape == EyeShape.rounded ? _radii(rng, max) : const CornerRadii(),
      mirror: mirror,
    );

List<EyeShape> _drawn(List<EyeShape> shapes) {
  final drawn = [
    for (final s in shapes)
      if (s != EyeShape.asData) s,
  ];
  return drawn.isEmpty ? const [EyeShape.square] : drawn;
}

/// A random style from [o] (ADR 0027): one value is drawn from [rng] per
/// part, in a fixed order, so a seed always gives the same style.
QrStyle rollStyle(
  Mix32 rng,
  QrRandomOptions o,
  int paletteSize, {
  QrPattern? pattern,
}) {
  final shape = rng.pick(moduleChoices(o));
  final range = scaleRange(shape, o);
  final scale = rng.step(
    range.min,
    range.max,
    _steps(range.min, range.max, 0.05),
  );
  final radius = rng.step(0.1, 0.5, 8);
  final max = maxEyeRadius(o);
  final frame = _eye(rng, rng.pick(frameChoices(o)), max);
  final ball = _eye(rng, rng.pick(ballChoices(o)), max / 2);
  final alignmentFrame = _eye(
    rng,
    rng.pick(_drawn(frameChoices(o))),
    1,
    mirror: false,
  );
  final alignmentBall = _eye(
    rng,
    rng.pick(_drawn(ballChoices(o))),
    0.5,
    mirror: false,
  );
  final outline = rng.pick(outlineChoices(o));
  return QrStyle(
    data: ModuleStyle(shape: shape, scale: scale, radius: radius),
    finderFrame: frame,
    finderBall: ball,
    alignmentFrame: alignmentFrame,
    alignmentBall: alignmentBall,
    silhouette: outline,
    silhouetteFit: rng.pick(fitChoices(o)),
    decoration: rng.pick(decorationChoices(o)),
    ringBand: 2 + rng.below(5),
    decorationSeed: rng.next(),
    paletteSize: paletteSize,
    paletteSeed: rng.next(),
    outerPadding: paddingOf(outline, o),
    pattern: pattern,
  );
}
