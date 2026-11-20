import 'dart:math' as math;
import 'dart:ui';

import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';

/// The window's outline, breathing in opacity; steady with reduced motion.
final class Pulse implements ScannerOverlay {
  /// Creates the overlay.
  const factory({Color color, double width}) = Pulse._;

  const new _({this.color = const Color(0xFFFFFFFF), this.width = 2});

  /// The colour at full strength.
  final Color color;

  /// Stroke width.
  final double width;

  @override
  void paint(Canvas canvas, OverlayFrame frame) {
    final wave = (math.sin(frame.phase * 2 * math.pi) + 1) / 2;
    final strength = frame.motion ? 0.35 + 0.65 * wave : 1.0;
    canvas.drawPath(
      frame.windowPath,
      Paint()
        ..color = color.withValues(alpha: color.a * strength)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }
}
