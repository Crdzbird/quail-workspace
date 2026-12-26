import 'dart:typed_data';

import 'package:quail/quail.dart';

/// Directed edges of [mesh] that have no partner running the other way
/// as often, and edges shared by more than two faces.
({int open, int shared}) meshEdges(List<Triangle> mesh) {
  final edges = <(Vertex, Vertex), int>{};
  for (final (a, b, c) in mesh) {
    for (final e in [(a, b), (b, c), (c, a)]) {
      edges[e] = (edges[e] ?? 0) + 1;
    }
  }
  var open = 0;
  var shared = 0;
  for (final MapEntry(key: (a, b), value: n) in edges.entries) {
    open += edges[(b, a)] == n ? 0 : 1;
    shared += n > 1 ? 1 : 0;
  }
  return (open: open, shared: shared);
}

/// The volume [mesh] encloses, by signed tetrahedra from the origin.
double meshVolume(List<Triangle> mesh) {
  var volume = 0.0;
  for (final (a, b, c) in mesh) {
    volume +=
        (a.$1 * (b.$2 * c.$3 - b.$3 * c.$2) -
            a.$2 * (b.$1 * c.$3 - b.$3 * c.$1) +
            a.$3 * (b.$1 * c.$2 - b.$2 * c.$1)) /
        6;
  }
  return volume;
}

/// Places where two dark modules of [code] touch only at a corner.
int diagonalTouches(QrCode code) {
  bool d(int x, int y) =>
      x >= 0 &&
      y >= 0 &&
      x < code.size &&
      y < code.size &&
      code.modules[y * code.size + x] == 1;
  var n = 0;
  for (var y = -1; y < code.size; y++) {
    for (var x = -1; x < code.size; x++) {
      final (a, b, c, e) = (d(x, y), d(x + 1, y), d(x, y + 1), d(x + 1, y + 1));
      n += (a && e && !b && !c) || (b && c && !a && !e) ? 1 : 0;
    }
  }
  return n;
}

/// The top view of the flat faces of [mesh] at height [z] above [fromY],
/// [scale] pixels per millimetre, dark where such a face is, as gray8.
({Uint8List gray, int width, int height}) topView(
  List<Triangle> mesh,
  double z,
  double fromY,
  double scale,
) {
  var (maxX, maxY) = (0.0, 0.0);
  for (final (a, _, _) in mesh) {
    (maxX, maxY) = (a.$1 > maxX ? a.$1 : maxX, a.$2 > maxY ? a.$2 : maxY);
  }
  final w = (maxX * scale).round();
  final h = ((maxY - fromY) * scale).round();
  final gray = Uint8List(w * h)..fillRange(0, w * h, 255);
  double side(Vertex p, Vertex q, double x, double y) =>
      (q.$1 - p.$1) * (y - p.$2) - (q.$2 - p.$2) * (x - p.$1);
  for (final (a, b, c) in mesh) {
    if (a.$3 != z || b.$3 != z || c.$3 != z || a.$2 < fromY) {
      continue;
    }
    final xs = [a.$1, b.$1, c.$1]..sort();
    final ys = [a.$2, b.$2, c.$2]..sort();
    final (x0, x1) = ((xs.first * scale).floor(), (xs.last * scale).ceil());
    final y0 = ((maxY - ys.last) * scale).floor();
    final y1 = ((maxY - ys.first) * scale).ceil();
    for (var py = y0; py < y1 && py < h; py++) {
      final y = maxY - (py + 0.5) / scale;
      for (var px = x0; px < x1 && px < w; px++) {
        final x = (px + 0.5) / scale;
        final inside =
            side(a, b, x, y) >= 0 &&
            side(b, c, x, y) >= 0 &&
            side(c, a, x, y) >= 0;
        gray[py * w + px] = inside ? 0 : gray[py * w + px];
      }
    }
  }
  return (gray: gray, width: w, height: h);
}
