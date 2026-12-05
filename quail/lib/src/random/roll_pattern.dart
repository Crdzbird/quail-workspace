import 'package:quail/src/api/qr_pattern.dart';
import 'package:quail/src/api/qr_pattern_style.dart';
import 'package:quail/src/random/mix32.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/qr_random_safety.dart';

QrPattern _safe(Mix32 rng, QrPatternStyle style) {
  if (style != QrPatternStyle.halftone) {
    return QrPattern(style: style);
  }
  final pitch = rng.pick(const [0.25, 1 / 3, 0.5]);
  return QrPattern(
    style: style,
    pitch: pitch,
    dark: rng.pick(const [0.9, 1.0, 1.05]),
    patternedFinders: pitch <= 1 / 3 && rng.below(2) == 0,
  );
}

QrPattern _any(Mix32 rng, QrPatternStyle style) => QrPattern(
  style: style,
  pitch: rng.step(0.25, 0.6, 7),
  light: rng.step(0.08, 0.2, 6),
  dark: rng.step(0.8, 1.1, 6),
  patternedFinders: rng.below(2) == 0,
);

/// A pattern for a random look, or none (ADR 0029), from its own [rng]
/// so the other parts of a look do not change. Without a list of styles
/// half the looks get one; the scannable mode draws only settings inside
/// the safe envelope.
QrPattern? rollPattern(Mix32 rng, QrRandomOptions o) {
  final styles = o.patterns;
  final chance = rng.below(2) == 0;
  if (styles == null ? !chance : styles.isEmpty) {
    return null;
  }
  final style = rng.pick(styles ?? QrPatternStyle.values);
  return o.safety == QrRandomSafety.scannable
      ? _safe(rng, style)
      : _any(rng, style);
}
