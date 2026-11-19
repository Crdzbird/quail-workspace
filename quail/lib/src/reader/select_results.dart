import 'dart:convert';
import 'dart:math' as math;

import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/qr_selection.dart';
import 'package:quail/src/reader/qr_selection_kind.dart';

/// Identity of a result across frames: its format and payload bytes.
String resultKey(QrReadResult r) =>
    '${r.info.formatName}:${base64.encode(r.rawBytes)}';

/// Centre of a result's corners, in source pixels.
({double x, double y}) resultCenter(QrReadResult r) => (
  x: r.corners.fold(0, (s, p) => s + p.x) / r.corners.length,
  y: r.corners.fold(0, (s, p) => s + p.y) / r.corners.length,
);

/// Area enclosed by a result's corners (shoelace formula), in pixels.
double resultArea(QrReadResult r) {
  var twice = 0;
  for (var i = 0; i < r.corners.length; i++) {
    final a = r.corners[i];
    final b = r.corners[(i + 1) % r.corners.length];
    twice += a.x * b.y - b.x * a.y;
  }
  return twice.abs() / 2;
}

/// The results of a frame of [size] that [selection] keeps.
List<QrReadResult> selectResults(
  List<QrReadResult> results,
  QrSelection selection, {
  required ({int width, int height}) size,
}) {
  final (:width, :height) = size;
  if (results.isEmpty) {
    return results;
  }
  double distance(QrReadResult r) {
    final c = resultCenter(r);
    return math.pow(c.x - width / 2, 2) + math.pow(c.y - height / 2, 2) * 1.0;
  }

  final window = selection.window;
  return switch (selection.kind) {
    QrSelectionKind.all => results,
    QrSelectionKind.first => [results.first],
    QrSelectionKind.nearestToCenter => [
      results.reduce((a, b) => distance(a) <= distance(b) ? a : b),
    ],
    QrSelectionKind.largest => [
      results.reduce((a, b) => resultArea(a) >= resultArea(b) ? a : b),
    ],
    QrSelectionKind.insideWindow => [
      for (final r in results)
        if (window != null &&
            window.contains(resultCenter(r).x, resultCenter(r).y))
          r,
    ],
  };
}
