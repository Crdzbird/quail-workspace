import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';

/// Paints glyph polygons (`glyphPolygons`) of a [side] module canvas,
/// [foreground] on [background].
final class GlyphPainter extends CustomPainter {
  /// Paints [polygons].
  const factory({
    required List<GlyphPolygon> polygons,
    required int side,
    required QrBrush foreground,
    required QrBrush background,
  }) = GlyphPainter._;

  const new _({
    required this.polygons,
    required this.side,
    required this.foreground,
    required this.background,
  });

  /// The dark polygons, in modules.
  final List<GlyphPolygon> polygons;

  /// Canvas side in modules.
  final int side;

  /// Brush of the dark parts.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final scale = size.shortestSide / side;
    final path = Path()..fillType = PathFillType.evenOdd;
    for (final p in polygons) {
      path.addPolygon([
        for (final (x, y) in p) Offset(x * scale, y * scale),
      ], true);
    }
    canvas
      ..drawRect(rect, background.toPaint(rect))
      ..drawPath(path, foreground.toPaint(rect));
  }

  @override
  bool shouldRepaint(GlyphPainter oldDelegate) =>
      oldDelegate.polygons != polygons ||
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background;
}
