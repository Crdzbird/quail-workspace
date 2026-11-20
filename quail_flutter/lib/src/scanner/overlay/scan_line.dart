import 'dart:ui';

import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';

/// A line sweeping down the window; hidden with reduced motion.
final class ScanLine implements ScannerOverlay {
  /// Creates the overlay.
  const factory({Color color, double width}) = ScanLine._;

  const new _({this.color = const Color(0xCC4CAF50), this.width = 2});

  /// The colour.
  final Color color;

  /// Stroke width.
  final double width;

  @override
  void paint(Canvas canvas, OverlayFrame frame) {
    if (!frame.motion) {
      return;
    }
    final w = frame.window;
    final y = w.top + w.height * frame.phase;
    canvas
      ..save()
      ..clipPath(frame.windowPath)
      ..drawLine(
        Offset(w.left, y),
        Offset(w.right, y),
        Paint()
          ..color = color
          ..strokeWidth = width,
      )
      ..restore();
  }
}
