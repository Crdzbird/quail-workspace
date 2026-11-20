import 'dart:ui';

import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';

/// L-shaped marks at the window's corners.
final class CornerBrackets implements ScannerOverlay {
  /// Creates the overlay; [length] is a share of the window's shorter side.
  const factory({Color color, double length, double width}) = CornerBrackets._;

  const new _({
    this.color = const Color(0xFFFFFFFF),
    this.length = 0.15,
    this.width = 4,
  });

  /// The colour.
  final Color color;

  /// Arm length as a share of the window's shorter side.
  final double length;

  /// Stroke width.
  final double width;

  @override
  void paint(Canvas canvas, OverlayFrame frame) {
    final w = frame.window;
    final arm = w.shortestSide * length;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (final (corner, dx, dy) in [
      (w.topLeft, 1.0, 1.0),
      (w.topRight, -1.0, 1.0),
      (w.bottomRight, -1.0, -1.0),
      (w.bottomLeft, 1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(corner.dx + dx * arm, corner.dy)
          ..lineTo(corner.dx, corner.dy)
          ..lineTo(corner.dx, corner.dy + dy * arm),
        paint,
      );
    }
  }
}
