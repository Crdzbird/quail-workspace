import 'dart:ui';

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scanner/overlay/overlay_frame.dart';
import 'package:quail_flutter/src/scanner/scanner_layers.dart';
import 'package:quail_flutter/src/scanner/view_codes.dart';

/// What overlays draw for [layers] in a view of [size]; with [follow]
/// the window moves to the code being read.
OverlayFrame layerFrame(
  ScannerLayers layers,
  QrViewport view,
  Size size,
  Rect rect, {
  required bool follow,
}) {
  final codes = viewCodes(layers.scanner.controller.frame.value, view);
  final window = follow ? codeBounds(codes) ?? rect : rect;
  return OverlayFrame(
    size: size,
    window: window,
    windowPath: layers.scanner.window.shape.build(window),
    codes: codes,
    phase: layers.phase.value,
    success: layers.success.value,
    motion: layers.motion,
  );
}
