import 'package:flutter/rendering.dart';
import 'package:quail/quail.dart';
import 'package:quail_flutter/src/brush/qr_brush.dart';

/// Paints a nested code with a [quietZone] of outer modules, [foreground]
/// on [background].
final class NestedPainter extends CustomPainter {
  /// Paints [code].
  const factory(
    QrNestedCode code,
    int quietZone,
    QrBrush foreground,
    QrBrush background,
  ) = NestedPainter._;

  const new _(this.code, this.quietZone, this.foreground, this.background);

  /// The nested code.
  final QrNestedCode code;

  /// Light margin in outer modules.
  final int quietZone;

  /// Brush of dark modules.
  final QrBrush foreground;

  /// Brush of the ground.
  final QrBrush background;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final k = size.shortestSide / (code.outer.size + 2 * quietZone);
    final path = Path();
    for (final (x, y, w, h) in code.darkRuns()) {
      path.addRect(
        Rect.fromLTWH((x + quietZone) * k, (y + quietZone) * k, w * k, h * k),
      );
    }
    canvas
      ..drawRect(rect, background.toPaint(rect))
      ..drawPath(path, foreground.toPaint(rect));
  }

  @override
  bool shouldRepaint(NestedPainter oldDelegate) =>
      oldDelegate.code != code ||
      oldDelegate.foreground != foreground ||
      oldDelegate.background != background;
}
