import 'dart:math';

import 'package:quail/src/geometry/qr_homography.dart';
import 'package:quail/src/grading/photo_luma.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_point.dart';

double _len(QrPoint a, QrPoint b) =>
    sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));

/// The brightness, 0 to 1, of every module centre of the [n] by [n]
/// symbol whose outer [corners] are in [photo], row by row, and of a ring
/// of quiet zone just outside it (ADR 0062): each is the mean of a window
/// a sixth of a module across, mapped through the corners. `xPitch` and
/// `yPitch` are the mean module width and height in pixels.
({List<double> modules, List<double> quiet, double xPitch, double yPitch})
moduleSamples(FrameView photo, List<QrPoint> corners, int n) {
  final [c0, c1, c2, c3] = corners;
  final xPitch = (_len(c0, c1) + _len(c3, c2)) / 2 / n;
  final yPitch = (_len(c0, c3) + _len(c1, c2)) / 2 / n;
  final h = QrHomography.fromCorners(corners);
  final radius = ((xPitch + yPitch) / 12).floor();
  double sample(double mx, double my) {
    final p = h.map(mx / n, my / n);
    return lumaAround(photo, p.x, p.y, radius);
  }

  return (
    modules: [
      for (var y = 0; y < n; y++)
        for (var x = 0; x < n; x++) sample(x + 0.5, y + 0.5),
    ],
    quiet: [
      for (var i = -1; i <= n; i++) ...[
        sample(i + 0.5, -0.5),
        sample(i + 0.5, n + 0.5),
        sample(-0.5, i + 0.5),
        sample(n + 0.5, i + 0.5),
      ],
    ],
    xPitch: xPitch,
    yPitch: yPitch,
  );
}
