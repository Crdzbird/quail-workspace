import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:quail_flutter/src/scanner/control_glyph.dart';

/// Draws a [ControlGlyph] in [color], so the default controls need no
/// icon font or design-system package.
final class GlyphPainter extends CustomPainter {
  /// Creates the painter.
  factory(ControlGlyph glyph, Color color) = GlyphPainter._;

  new _(this.glyph, this.color);

  /// What to draw.
  final ControlGlyph glyph;

  /// The colour.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final paint = Paint()
      ..color = color
      ..strokeWidth = s * 0.08
      ..strokeJoin = StrokeJoin.round
      ..style = glyph == ControlGlyph.torchOn
          ? PaintingStyle.fill
          : PaintingStyle.stroke;
    Offset p(double x, double y) => Offset(x * s, y * s);
    final path = switch (glyph) {
      ControlGlyph.torchOn || ControlGlyph.torchOff =>
        Path()..addPolygon([
          p(0.58, 0.08),
          p(0.24, 0.56),
          p(0.48, 0.56),
          p(0.40, 0.92),
          p(0.76, 0.42),
          p(0.52, 0.42),
        ], true),
      ControlGlyph.switchCamera =>
        Path()
          ..addArc(
            Rect.fromCircle(center: p(0.5, 0.5), radius: s * 0.32),
            0.3,
            math.pi - 0.6,
          )
          ..addArc(
            Rect.fromCircle(center: p(0.5, 0.5), radius: s * 0.32),
            math.pi + 0.3,
            math.pi - 0.6,
          )
          ..addPolygon([p(0.70, 0.34), p(0.84, 0.50), p(0.94, 0.30)], false)
          ..addPolygon([p(0.30, 0.66), p(0.16, 0.50), p(0.06, 0.70)], false),
      ControlGlyph.image =>
        Path()
          ..addRRect(
            RRect.fromLTRBR(
              s * 0.12,
              s * 0.2,
              s * 0.88,
              s * 0.8,
              Radius.circular(s * 0.06),
            ),
          )
          ..addPolygon([
            p(0.2, 0.72),
            p(0.42, 0.46),
            p(0.58, 0.62),
            p(0.68, 0.52),
            p(0.8, 0.72),
          ], false),
    };
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
