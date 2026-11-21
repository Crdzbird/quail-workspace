import 'dart:ui';

import 'package:quail/quail.dart';

/// Converts a path IR layer into a [Path] in units, filled even-odd, or
/// non-zero for layers that ask for it (chains, ADR 0025).
Path buildLayerPath(QrPathLayer layer) {
  final path = Path()
    ..fillType = layer.nonZero ? PathFillType.nonZero : PathFillType.evenOdd;
  final p = layer.points;
  var i = 0;
  for (final verb in layer.verbs) {
    switch (PathVerb.values[verb]) {
      case PathVerb.move:
        path.moveTo(p[i].toDouble(), p[i + 1].toDouble());
      case PathVerb.line:
        path.lineTo(p[i].toDouble(), p[i + 1].toDouble());
      case PathVerb.quad:
        path.quadraticBezierTo(
          p[i].toDouble(),
          p[i + 1].toDouble(),
          p[i + 2].toDouble(),
          p[i + 3].toDouble(),
        );
      case PathVerb.cubic:
        path.cubicTo(
          p[i].toDouble(),
          p[i + 1].toDouble(),
          p[i + 2].toDouble(),
          p[i + 3].toDouble(),
          p[i + 4].toDouble(),
          p[i + 5].toDouble(),
        );
      case PathVerb.close:
        path.close();
    }
    i += 2 * PathVerb.values[verb].pointCount;
  }
  return path;
}
