import 'dart:ui';

import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';

/// After a confirmed code, the window's corners move onto the code's.
final class SuccessMorph implements ScannerOverlay {
  /// Creates the overlay.
  const factory({Color color, double width}) = SuccessMorph._;

  const new _({this.color = const Color(0xFF4CAF50), this.width = 4});

  /// The colour.
  final Color color;

  /// Stroke width.
  final double width;

  @override
  void paint(Canvas canvas, OverlayFrame frame) {
    if (frame.success <= 0 || frame.codes.isEmpty) {
      return;
    }
    final w = frame.window;
    final from = [w.topLeft, w.topRight, w.bottomRight, w.bottomLeft];
    final to = frame.codes.first;
    final points = [
      for (var i = 0; i < 4; i++) Offset.lerp(from[i], to[i], frame.success)!,
    ];
    canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }
}
