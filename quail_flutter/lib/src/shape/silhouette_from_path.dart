import 'dart:math' as math;
import 'dart:ui';

import 'package:quail/quail.dart';

/// A custom outline from the first closed contour of [path] (ADR 0021):
/// [samples] points (16 to 512) evenly spaced along it, scaled and
/// centred into the unit square. Curves are followed, so any Flutter path
/// (an SVG icon, a logo silhouette) can shape a code. Throws an
/// [ArgumentError] when [path] has no contour.
QrSilhouette silhouetteFromPath(Path path, {int samples = 128}) {
  final metric = path.computeMetrics().firstOrNull;
  if (metric == null || metric.length <= 0) {
    throw ArgumentError.value(path, 'path', 'has no contour');
  }
  final n = math.max(16, math.min(512, samples));
  return QrSilhouette.custom([
    for (var i = 0; i < n; i++)
      switch (metric.getTangentForOffset(metric.length * i / n)) {
        final Tangent t => (t.position.dx, t.position.dy),
        null => (0.0, 0.0),
      },
  ], fit: true);
}
