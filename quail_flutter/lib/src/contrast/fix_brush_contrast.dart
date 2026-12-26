import 'dart:ui';

import 'package:quail_flutter/src/brush/linear_gradient_brush.dart';
import 'package:quail_flutter/src/brush/palette_brush.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/radial_gradient_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/brush/sweep_gradient_brush.dart';
import 'package:quail_flutter/src/contrast/fix_contrast.dart';

/// [brush] with every colour passed through `fixContrast` against
/// [background]. Solid, gradient and palette brushes are fixed; image and
/// shader brushes, whose colours are unknown, come back unchanged.
QrBrush fixBrushContrast(
  QrBrush brush,
  Color background, {
  double minimum = 4.5,
}) {
  List<Color> fix(List<Color> colors) => [
    for (final c in colors) fixContrast(c, background, minimum: minimum),
  ];
  return switch (brush) {
    SolidBrush(:final color) => SolidBrush(
      fixContrast(color, background, minimum: minimum),
    ),
    LinearGradientBrush b => LinearGradientBrush(
      colors: fix(b.colors),
      stops: b.stops,
      begin: b.begin,
      end: b.end,
    ),
    RadialGradientBrush b => RadialGradientBrush(
      colors: fix(b.colors),
      stops: b.stops,
      center: b.center,
      radius: b.radius,
    ),
    SweepGradientBrush b => SweepGradientBrush(
      colors: fix(b.colors),
      stops: b.stops,
      center: b.center,
      startAngle: b.startAngle,
      endAngle: b.endAngle,
    ),
    PaletteBrush b => PaletteBrush(fix(b.colors)),
    _ => brush,
  };
}
