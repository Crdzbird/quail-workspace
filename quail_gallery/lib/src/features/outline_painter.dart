import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// Strokes merged module outlines like a cutter's path.
final class OutlinePainter extends CustomPainter {
  /// Paints [loops] of a [side] module canvas.
  const factory(List<Outline> loops, int side) = OutlinePainter._;

  const new _(this.loops, this.side);

  /// The outlines, in modules.
  final List<Outline> loops;

  /// Canvas side in modules.
  final int side;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.shortestSide / side;
    final path = Path();
    for (final l in loops) {
      path.addPolygon([for (final (x, y) in l) Offset(x * k, y * k)], true);
    }
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFFFFFFFF))
      ..drawPath(
        path,
        Paint()
          ..color = const Color(0xFFD32F2F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
  }

  @override
  bool shouldRepaint(OutlinePainter oldDelegate) => oldDelegate.loops != loops;
}
