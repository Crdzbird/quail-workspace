import 'package:quail/src/analyzer/qr_analyzer.dart';
import 'package:quail/src/analyzer/qr_safe_envelope.dart';
import 'package:quail/src/api/logo_solver.dart';
import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/random/colour_math.dart';
import 'package:quail/src/random/mix32.dart';
import 'package:quail/src/random/qr_color_scheme.dart';
import 'package:quail/src/random/qr_fill_mode.dart';
import 'package:quail/src/random/qr_random_look.dart';
import 'package:quail/src/random/qr_random_options.dart';
import 'package:quail/src/random/random_choices.dart';
import 'package:quail/src/random/roll_colors.dart';
import 'package:quail/src/random/roll_pattern.dart';
import 'package:quail/src/random/roll_style.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';

QrLogo _logo(Mix32 rng, QrRandomOptions o) {
  final range = logoShareRange(o);
  final steps = ((range.max - range.min) / 0.01).round();
  return QrLogo.share(
    rng.step(range.min, range.max, steps),
    shape: rng.pick(logoChoices(o)),
    cornerRadius: 0.25,
  );
}

/// The smallest version at level H that holds [logo] at its share, as
/// `QuailCode` picks it.
EncodeOptions _encoding(String data, QrLogo? logo) {
  if (logo == null) {
    return const EncodeOptions();
  }
  final first = const QrEncoder(options: EncodeOptions(ecc: EccLevel.high))
      .encode(data);
  for (var v = first.version; v <= 40; v++) {
    final options = EncodeOptions(ecc: EccLevel.high, minVersion: v);
    final code = QrEncoder(options: options).encode(data);
    if (code.version == v && solveLogo(code, logo).fits) {
      return options;
    }
  }
  return const EncodeOptions(ecc: EccLevel.high);
}

double _contrast(QrColorScheme c) => [
  for (final f in [...c.fills, c.eyes]) contrastOf(f, c.background),
].reduce((a, b) => a < b ? a : b);

/// Rolls one look for [data] from [seed] and judges it.
QrRandomLook rollLook(
  String data,
  int seed,
  QrRandomOptions o, {
  required bool logo,
}) {
  final rng = Mix32(seed);
  final colors = rollColors(rng, o);
  final palette = colors.mode == QrFillMode.palette ? colors.fills.length : 0;
  final style = rollStyle(
    rng,
    o,
    palette,
    pattern: rollPattern(Mix32(seed ^ 0x2D9A6F1B), o),
  );
  final spec = logo ? _logo(rng, o) : null;
  final encodeOptions = _encoding(data, spec);
  final code = QrEncoder(options: encodeOptions).encode(data);
  final solution = spec == null ? null : solveLogo(code, spec);
  final contrast = _contrast(colors);
  return QrRandomLook(
    seed: seed,
    style: style,
    colors: colors,
    encodeOptions: encodeOptions,
    logo: spec,
    report: QrAnalyzer(style: style).analyze(
      code,
      hidden: solution != null && solution.fits ? solution.hidden : null,
      contrast: contrast,
      inverted: colors.inverted,
    ),
    inside: QrSafeEnvelope(
      code: code,
      logo: spec,
      contrast: contrast,
      inverted: colors.inverted,
    ).check(style).isEmpty,
  );
}
