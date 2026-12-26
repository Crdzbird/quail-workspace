import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/linear_gradient_brush.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/radial_gradient_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/contrast/fix_contrast.dart';
import 'package:quail_flutter/src/fingerprint/fingerprint_choices.dart';
import 'package:quail_flutter/src/fingerprint/quail_fingerprint.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';

const Color _white = Color(0xFFFFFFFF);

Color _hue(int index) =>
    HSLColor.fromAHSL(1, fingerprintHues[index].$2, 0.75, 0.4).toColor();

QrBrush _brush(int pattern, List<Color> colors) => switch (pattern) {
  0 => LinearGradientBrush(
    colors: colors,
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  ),
  1 => LinearGradientBrush(
    colors: colors,
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
  2 => LinearGradientBrush(colors: colors),
  _ => RadialGradientBrush(colors: colors, radius: 0.7),
};

/// The fingerprint look of [data] for the 12 visible [bits] of its hash
/// (ADR 0066): 3 bits pick the main hue, 2 the second colour, 3 the
/// module shape, 2 the eyes and 2 how the colours run. Both colours are
/// fixed to 4.5:1 with `fixContrast` on a ground of white tinted 6%
/// toward the main hue.
QuailFingerprint fingerprintLook(String data, int hash, int bits) {
  final hue = bits & 7;
  final accent = (hue + fingerprintAccents[bits >> 3 & 3]) % 8;
  final (module, moduleStyle) = fingerprintModules[bits >> 5 & 7];
  final (eyes, frame, ball) = fingerprintEyes[bits >> 8 & 3];
  final pattern = bits >> 10 & 3;
  final ground = Color.lerp(_white, _hue(hue), 0.06)!;
  final colors = [
    fixContrast(_hue(hue), ground),
    fixContrast(_hue(accent), ground),
  ];
  return QuailFingerprint(
    data: data,
    hash: hash,
    bits: bits,
    features: [
      fingerprintHues[hue].$1,
      fingerprintHues[accent].$1,
      module,
      eyes,
      fingerprintPatterns[pattern],
    ],
    style: QrStyle(
      data: moduleStyle,
      finderFrame: frame,
      finderBall: ball,
      alignmentFrame: frame,
      alignmentBall: ball,
    ),
    brushes: QuailBrushes(foreground: _brush(pattern, colors)),
    background: QuailBackground(brush: SolidBrush(ground)),
  );
}
