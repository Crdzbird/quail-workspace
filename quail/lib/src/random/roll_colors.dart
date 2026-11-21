import 'package:quail/src/api/qr_color.dart';
import 'package:quail/src/random/colour_math.dart';
import 'package:quail/src/random/mix32.dart';
import 'package:quail/src/random/qr_color_scheme.dart';
import 'package:quail/src/random/qr_fill_mode.dart';
import 'package:quail/src/random/qr_random_colors.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/qr_random_safety.dart';

int _hue(Mix32 rng, QrRandomColors c) {
  final range = c.hues;
  if (range == null) {
    return rng.below(360);
  }
  final span = ((range.to - range.from) % 360 + 360) % 360;
  return range.from + rng.below(span + 1);
}

QrColor _background(Mix32 rng, QrRandomColors c, bool dark) => dark
    ? hsl(_hue(rng, c), 0.3, rng.step(0.06, 0.18, 6))
    : hsl(_hue(rng, c), rng.step(0, 0.3, 6), rng.step(0.94, 1, 6));

QrColor _fill(Mix32 rng, QrRandomColors c, QrColor back, bool dark, bool safe) {
  final hue = _hue(rng, c);
  final saturation = rng.step(0.45, 0.9, 9);
  var light = dark ? rng.step(0.6, 0.85, 5) : rng.step(0.12, 0.4, 7);
  var colour = hsl(hue, saturation, light);
  while (safe && !reaches(colour, back, 45) && light > 0 && light < 1) {
    light = dark ? light + 0.04 : light - 0.04;
    colour = hsl(hue, saturation, light.clamp(0, 1));
  }
  return colour;
}

/// Random colours from [o] (ADR 0027). In the scannable mode generated
/// fills are darkened until they reach a contrast of 4.5 with the light
/// background; colours the caller fixed are used as they are.
QrColorScheme rollColors(Mix32 rng, QrRandomOptions o) {
  final c = o.colors;
  final safe = o.safety == QrRandomSafety.scannable;
  final dark = c.darkBackground ?? (!safe && rng.below(4) == 0);
  final mode = rng.pick(c.modes ?? QrFillMode.values);
  final count = switch (mode) {
    QrFillMode.solid => 1,
    QrFillMode.linearGradient => 2 + rng.below(2),
    QrFillMode.palette => 3 + rng.below(3),
  };
  final back = c.background ?? _background(rng, c, dark);
  final fixed = c.fills;
  QrColor next() =>
      fixed != null ? rng.pick(fixed) : _fill(rng, c, back, dark, safe);
  final fills = [for (var i = 0; i < count; i++) next()];
  return QrColorScheme(
    background: back,
    mode: mode,
    fills: fills,
    eyes: rng.below(2) == 0 ? fills.first : next(),
    angle: rng.step(0, 315, 7),
  );
}
