import 'dart:math' as math;
import 'dart:ui';

import 'package:quail/quail.dart';

/// A custom outline from [path] (ADR 0021, ADR 0025): every contour is
/// merged into one shape first, so a figure drawn from overlapping parts
/// (a body, a head, ears) works, then [samples] points (16 to 512) are
/// taken evenly along the longest outer contour and scaled into the unit
/// square. Holes and separate islands are filled or dropped. The code goes
/// to the widest spot of the figure. Throws an [ArgumentError] when [path]
/// has no contour.
QrSilhouette silhouetteFromPath(Path path, {int samples = 256}) {
  var merged = Path();
  for (final contour in path.computeMetrics()) {
    merged = Path.combine(
      PathOperation.union,
      merged,
      contour.extractPath(0, contour.length)..close(),
    );
  }
  PathMetric? metric;
  for (final contour in merged.computeMetrics()) {
    if (metric == null || contour.length > metric.length) {
      metric = contour;
    }
  }
  if (metric == null || metric.length <= 0) {
    throw ArgumentError.value(path, 'path', 'has no contour');
  }
  final outer = metric;
  final n = math.max(16, math.min(512, samples));
  return QrSilhouette.custom([
    for (var i = 0; i < n; i++)
      switch (outer.getTangentForOffset(outer.length * i / n)) {
        final Tangent t => (t.position.dx, t.position.dy),
        null => (0.0, 0.0),
      },
  ], fit: true);
}
