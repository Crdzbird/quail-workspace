import 'dart:ui';

import 'package:quail/quail.dart';

/// A glyph from [path], drawn in the unit square, each contour flattened
/// to points [step] apart along it (ADR 0050).
QrGlyph glyphFromPath(Path path, {double step = 0.02}) => QrGlyph([
  for (final metric in path.computeMetrics())
    [
      for (var d = 0.0; d < metric.length; d += step)
        if (metric.getTangentForOffset(d) case final t?)
          (t.position.dx, t.position.dy),
    ],
]);
