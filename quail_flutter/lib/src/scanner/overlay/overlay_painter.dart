import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';

/// Paints [overlays] in order from [frame], repainting with `repaint`.
final class OverlayPainter extends CustomPainter {
  /// Creates the painter.
  factory(
    List<ScannerOverlay> overlays,
    OverlayFrame Function(Size size) frame, {
    Listenable? repaint,
  }) = OverlayPainter._;

  new _(this.overlays, this.frame, {super.repaint});

  /// The layers.
  final List<ScannerOverlay> overlays;

  /// Builds the frame for the size painted.
  final OverlayFrame Function(Size size) frame;

  @override
  void paint(Canvas canvas, Size size) {
    final now = frame(size);
    for (final overlay in overlays) {
      overlay.paint(canvas, now);
    }
  }

  @override
  bool shouldRepaint(OverlayPainter oldDelegate) => true;
}
