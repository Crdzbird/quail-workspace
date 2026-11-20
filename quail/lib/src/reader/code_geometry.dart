import 'dart:math' as math;

import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/reader/qr_read_result.dart';

double _length(QrPoint a, QrPoint b) =>
    math.sqrt(math.pow(a.x - b.x, 2) + math.pow(a.y - b.y, 2) * 1.0);

/// Side lengths of a result's quadrilateral, in pixels.
List<double> sideLengths(QrReadResult r) => [
  for (var i = 0; i < 4; i++) _length(r.corners[i], r.corners[(i + 1) % 4]),
];

/// Mean module size in pixels, or null when the version is unknown.
double? moduleSize(QrReadResult r) {
  final version = r.info.version;
  if (version == null) {
    return null;
  }
  final sides = sideLengths(r);
  return sides.reduce((a, b) => a + b) / 4 / (version * 4 + 17);
}

/// Longest over shortest side; 1 for a code seen straight on.
double perspectiveRatio(QrReadResult r) {
  final sides = sideLengths(r);
  final shortest = sides.reduce(math.min);
  return shortest <= 0 ? double.infinity : sides.reduce(math.max) / shortest;
}
