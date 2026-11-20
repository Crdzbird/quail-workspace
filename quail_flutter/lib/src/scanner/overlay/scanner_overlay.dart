import 'dart:ui';

import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';

/// One layer drawn over the preview (ADR 0020); overlays draw in list
/// order.
abstract interface class ScannerOverlay {
  /// Draws onto [canvas] from [frame].
  void paint(Canvas canvas, OverlayFrame frame);
}
