import 'dart:ui';

import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/overlay/scanner_overlay.dart';

/// Darkens everything outside the scan window.
final class DimOutside implements ScannerOverlay {
  /// Creates the overlay.
  const factory({Color color}) = DimOutside._;

  const new _({this.color = const Color(0x99000000)});

  /// The tint.
  final Color color;

  @override
  void paint(Canvas canvas, OverlayFrame frame) => canvas.drawPath(
    Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & frame.size),
      frame.windowPath,
    ),
    Paint()..color = color,
  );
}
