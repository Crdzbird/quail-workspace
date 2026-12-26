import 'dart:ui';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';

/// The corners of every valid code in [frame], in view coordinates of
/// [viewport].
List<List<Offset>> viewCodes(QrScanFrame? frame, QrViewport viewport) => [
  for (final r in frame?.results ?? const <QrReadResult>[])
    if (r.isValid && r.corners.length == 4)
      [for (final p in viewport.pointsToView(r.corners)) Offset(p.x, p.y)],
];

/// The bounds of the first of [codes], grown by a fifth, or null.
Rect? codeBounds(List<List<Offset>> codes) {
  if (codes.isEmpty) {
    return null;
  }
  final xs = codes.first.map((p) => p.dx);
  final ys = codes.first.map((p) => p.dy);
  final r = Rect.fromLTRB(
    xs.reduce((a, b) => a < b ? a : b),
    ys.reduce((a, b) => a < b ? a : b),
    xs.reduce((a, b) => a > b ? a : b),
    ys.reduce((a, b) => a > b ? a : b),
  );
  return r.inflate(r.shortestSide / 5);
}

/// The view position of [result]'s centre.
Offset viewCenter(QrViewport viewport, QrReadResult result) {
  final c = resultCenter(result);
  final v = viewport.toView(c.x, c.y);
  return Offset(v.x, v.y);
}
