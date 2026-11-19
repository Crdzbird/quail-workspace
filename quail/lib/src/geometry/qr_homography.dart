import 'package:meta/meta.dart';
import 'package:quail/src/reader/qr_point.dart';

/// The projective transform from the unit square to a code's corners
/// (R17): (0, 0), (1, 0), (1, 1) and (0, 1) map to the four corners in
/// order (P. Heckbert's square-to-quad closed form).
@immutable
final class QrHomography {
  /// Creates the transform from row-major [m] (9 values).
  const factory(List<double> m) = QrHomography._;

  const new _(this.m);

  /// The transform for [corners] (top left, top right, bottom right,
  /// bottom left).
  factory fromCorners(List<QrPoint> corners) {
    final [p0, p1, p2, p3] = corners;
    final (x0, y0, x1, y1) = (p0.x * 1.0, p0.y * 1.0, p1.x * 1.0, p1.y * 1.0);
    final (x2, y2, x3, y3) = (p2.x * 1.0, p2.y * 1.0, p3.x * 1.0, p3.y * 1.0);
    final sx = x0 - x1 + x2 - x3;
    final sy = y0 - y1 + y2 - y3;
    if (sx == 0 && sy == 0) {
      return QrHomography([
        x1 - x0,
        x3 - x0,
        x0,
        y1 - y0,
        y3 - y0,
        y0,
        0,
        0,
        1,
      ]);
    }
    final dx1 = x1 - x2;
    final dx2 = x3 - x2;
    final dy1 = y1 - y2;
    final dy2 = y3 - y2;
    final den = dx1 * dy2 - dx2 * dy1;
    final g = (sx * dy2 - dx2 * sy) / den;
    final h = (dx1 * sy - sx * dy1) / den;
    return QrHomography([
      x1 - x0 + g * x1,
      x3 - x0 + h * x3,
      x0,
      y1 - y0 + g * y1,
      y3 - y0 + h * y3,
      y0,
      g,
      h,
      1,
    ]);
  }

  /// Row-major 3 x 3 matrix.
  final List<double> m;

  /// The image point of unit-square point ([u], [v]).
  ({double x, double y}) map(double u, double v) {
    final w = m[6] * u + m[7] * v + m[8];
    return (
      x: (m[0] * u + m[1] * v + m[2]) / w,
      y: (m[3] * u + m[4] * v + m[5]) / w,
    );
  }
}
