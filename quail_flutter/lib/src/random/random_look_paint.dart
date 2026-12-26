import 'dart:math' as math;

import 'package:flutter/painting.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/linear_gradient_brush.dart';
import 'package:quail_flutter/src/brush/palette_brush.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';
import 'package:quail_flutter/src/brush/solid_brush.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_code.dart';
import 'package:quail_flutter/src/widget/quail_logo.dart';

Color _color(QrColor c) => Color(c.argb);

/// Brushes, background and a widget for a random look (ADR 0027).
extension QrRandomLookPaint on QrRandomLook {
  /// The module fill of this look's colour scheme.
  QrBrush get fill {
    final c = colors;
    final list = [for (final f in c.fills) _color(f)];
    final a = c.angle * math.pi / 180;
    return switch (c.mode) {
      QrFillMode.solid => SolidBrush(list.first),
      QrFillMode.palette => PaletteBrush(list),
      QrFillMode.linearGradient => LinearGradientBrush(
        colors: list,
        begin: Alignment(-math.cos(a), -math.sin(a)),
        end: Alignment(math.cos(a), math.sin(a)),
      ),
    };
  }

  /// Every layer's brush: the fill, and the eye colour for the patterns.
  QuailBrushes get brushes {
    final eyes = SolidBrush(_color(colors.eyes));
    return QuailBrushes(
      foreground: fill,
      fills: {
        LayerRole.finderFrame: eyes,
        LayerRole.finderBall: eyes,
        LayerRole.alignmentFrame: eyes,
        LayerRole.alignmentBall: eyes,
      },
    );
  }

  /// The background, filling the outline.
  QuailBackground get background =>
      QuailBackground(brush: SolidBrush(_color(colors.background)));

  /// A widget drawing [data] with this look; [logo] fills the logo spec
  /// when the look has one.
  QuailCode toQuailCode(String data, {ImageProvider? logo}) {
    final spec = this.logo;
    return QuailCode(
      data: data,
      encodeOptions: encodeOptions,
      style: style,
      brushes: brushes,
      background: background,
      logo: logo == null || spec == null
          ? null
          : QuailLogo(image: logo, spec: spec),
    );
  }
}
