import 'dart:math' as math;

import 'package:quail/src/geometry/qr_fit.dart';

/// Rotates image point ([x], [y]) of a [w] x [h] image clockwise by
/// [rotation] degrees (0, 90, 180, 270).
(double, double) rotatePoint(
  double x,
  double y,
  double w,
  double h,
  int rotation,
) => switch (rotation) {
  90 => (h - y, x),
  180 => (w - x, h - y),
  270 => (y, w - x),
  _ => (x, y),
};

/// Inverse of [rotatePoint].
(double, double) unrotatePoint(
  double x,
  double y,
  double w,
  double h,
  int rotation,
) => switch (rotation) {
  90 => (y, h - x),
  180 => (w - x, h - y),
  270 => (w - y, x),
  _ => (x, y),
};

/// Scale and offset placing an [rw] x [rh] image in a [vw] x [vh] view.
({double sx, double sy, double dx, double dy}) placement(
  double rw,
  double rh,
  double vw,
  double vh,
  QrFit fit,
) {
  final sx = vw / rw;
  final sy = vh / rh;
  final s = fit == QrFit.contain ? math.min(sx, sy) : math.max(sx, sy);
  final (ax, ay) = fit == QrFit.fill ? (sx, sy) : (s, s);
  return (sx: ax, sy: ay, dx: (vw - rw * ax) / 2, dy: (vh - rh * ay) / 2);
}
