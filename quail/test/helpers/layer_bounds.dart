import 'dart:math' as math;

import 'package:quail/quail.dart';

/// The box around [layer] in units, with quadratic and cubic curves
/// flattened at 16 steps so that control points do not widen it.
({double left, double top, double right, double bottom}) layerBounds(
  QrPathLayer layer,
) {
  var left = double.infinity;
  var top = double.infinity;
  var right = double.negativeInfinity;
  var bottom = double.negativeInfinity;
  void add(double x, double y) {
    left = math.min(left, x);
    top = math.min(top, y);
    right = math.max(right, x);
    bottom = math.max(bottom, y);
  }

  final p = layer.points;
  var i = 0;
  var x = 0.0;
  var y = 0.0;
  for (final v in layer.verbs) {
    final verb = PathVerb.values[v];
    final pts = [
      for (var k = 0; k < verb.pointCount; k++)
        (p[i + 2 * k].toDouble(), p[i + 2 * k + 1].toDouble()),
    ];
    for (var s = 1; s <= 16 && pts.length > 1; s++) {
      final t = s / 16;
      final u = 1 - t;
      final (a, b) = pts.length == 2
          ? (
              u * u * x + 2 * u * t * pts[0].$1 + t * t * pts[1].$1,
              u * u * y + 2 * u * t * pts[0].$2 + t * t * pts[1].$2,
            )
          : (
              u * u * u * x +
                  3 * u * u * t * pts[0].$1 +
                  3 * u * t * t * pts[1].$1 +
                  t * t * t * pts[2].$1,
              u * u * u * y +
                  3 * u * u * t * pts[0].$2 +
                  3 * u * t * t * pts[1].$2 +
                  t * t * t * pts[2].$2,
            );
      add(a, b);
    }
    if (pts.isNotEmpty) {
      (x, y) = pts.last;
      add(x, y);
    }
    i += 2 * verb.pointCount;
  }
  return (left: left, top: top, right: right, bottom: bottom);
}
