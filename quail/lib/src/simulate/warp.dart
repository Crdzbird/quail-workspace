import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/simulate/gray.dart';

List<double> _invert(List<double> m) {
  final [a, b, c, d, e, f, g, h, i] = m;
  final co = [
    e * i - f * h,
    c * h - b * i,
    b * f - c * e,
    f * g - d * i,
    a * i - c * g,
    c * d - a * f,
    d * h - e * g,
    b * g - a * h,
    a * e - b * d,
  ];
  final det = a * co[0] + b * co[3] + c * co[6];
  return [for (final v in co) v / det];
}

/// [g] seen with its plane turned [degrees] about the vertical axis, from a
/// camera 2.5 widths away, on a canvas of the same size.
Gray tilt(Gray g, double degrees) {
  final t = degrees * pi / 180;
  final d = 2.5 * g.w;
  final half = g.w / 2;
  ({double x, double y}) project(double x, double y) {
    final z = d + x * sin(t);
    return (x: d * x * cos(t) / z + half, y: d * y / z + g.h / 2);
  }

  final q = [
    project(-half, -g.h / 2),
    project(half, -g.h / 2),
    project(half, g.h / 2),
    project(-half, g.h / 2),
  ];
  final sx = q[0].x - q[1].x + q[2].x - q[3].x;
  final sy = q[0].y - q[1].y + q[2].y - q[3].y;
  final dx1 = q[1].x - q[2].x;
  final dx2 = q[3].x - q[2].x;
  final dy1 = q[1].y - q[2].y;
  final dy2 = q[3].y - q[2].y;
  final den = dx1 * dy2 - dx2 * dy1;
  final gg = (sx * dy2 - dx2 * sy) / den;
  final hh = (dx1 * sy - sx * dy1) / den;
  final inv = _invert([
    q[1].x - q[0].x + gg * q[1].x,
    q[3].x - q[0].x + hh * q[3].x,
    q[0].x,
    q[1].y - q[0].y + gg * q[1].y,
    q[3].y - q[0].y + hh * q[3].y,
    q[0].y,
    gg,
    hh,
    1,
  ]);
  final px = Uint8List(g.w * g.h);
  for (var y = 0; y < g.h; y++) {
    for (var x = 0; x < g.w; x++) {
      final (fx, fy) = (x + 0.5, y + 0.5);
      final w = inv[6] * fx + inv[7] * fy + inv[8];
      final u = (inv[0] * fx + inv[1] * fy + inv[2]) / w;
      final v = (inv[3] * fx + inv[4] * fy + inv[5]) / w;
      px[y * g.w + x] = clampByte(sample(g, u * g.w, v * g.h));
    }
  }
  return (px: px, w: g.w, h: g.h);
}
