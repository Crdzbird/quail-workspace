import 'dart:ui';

import 'package:quail/quail.dart';

/// Replays [layer] into the path [target] returns for each subpath index.
void _replay(QrPathLayer layer, Path Function(int subpath) target) {
  final p = layer.points;
  var i = 0;
  var subpath = -1;
  var path = Path();
  for (final verb in layer.verbs) {
    switch (PathVerb.values[verb]) {
      case PathVerb.move:
        path = target(++subpath)..moveTo(p[i].toDouble(), p[i + 1].toDouble());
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
}

PathFillType _fill(QrPathLayer layer) =>
    layer.nonZero ? PathFillType.nonZero : PathFillType.evenOdd;

/// Converts a path IR layer into a [Path] in units, filled even-odd, or
/// non-zero for layers that ask for it (chains, ADR 0025).
Path buildLayerPath(QrPathLayer layer) {
  final path = Path()..fillType = _fill(layer);
  _replay(layer, (_) => path);
  return path;
}

/// The subpaths of a palette layer (ADR 0025) by slot: element s holds
/// every subpath whose group id is s. Empty for other layers.
List<Path> buildSlotPaths(QrPathLayer layer) {
  final slots = <Path>[];
  if (!layer.palette) {
    return slots;
  }
  _replay(layer, (subpath) {
    final slot = layer.groups[subpath];
    while (slots.length <= slot) {
      slots.add(Path()..fillType = _fill(layer));
    }
    return slots[slot];
  });
  return slots;
}
