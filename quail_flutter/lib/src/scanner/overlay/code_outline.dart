import 'dart:ui';

import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';

/// The outline of every code read in the latest frame.
final class CodeOutline implements ScannerOverlay {
  /// Creates the overlay.
  const factory({Color color, double width}) = CodeOutline._;

  const new _({this.color = const Color(0xFF4CAF50), this.width = 3});

  /// The colour.
  final Color color;

  /// Stroke width.
  final double width;

  @override
  void paint(Canvas canvas, OverlayFrame frame) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round;
    for (final corners in frame.codes) {
      canvas.drawPath(Path()..addPolygon(corners, true), paint);
    }
  }
}
