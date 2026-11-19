import 'package:quail/src/reference/segment.dart';
import 'package:quail/src/reference/segment_factory.dart';
import 'package:quail/src/reference/segment_mode.dart';
import 'package:quail/src/reference/utf8_points.dart';

const List<SegmentMode> _order = [
  SegmentMode.byte,
  SegmentMode.alphanumeric,
  SegmentMode.numeric,
];
const int _infinity = 0x3FFFFFFF;

int _charCost(int mode, CodePoint point) => switch (_order[mode]) {
  SegmentMode.alphanumeric =>
    alphanumericIndex(point.value) >= 0 ? 33 : _infinity,
  SegmentMode.numeric => isNumeric(point.value) ? 20 : _infinity,
  _ => 48 * point.length,
};

List<int> _chooseModes(List<CodePoint> points, int version) {
  final header = [
    for (final mode in _order) 6 * (4 + mode.charCountBits(version)),
  ];
  final n = points.length;
  final cost = List.generate(n, (_) => List.filled(3, _infinity));
  final from = List.generate(n, (_) => List.filled(3, -1));
  for (var i = 0; i < n; i++) {
    for (var m = 0; m < 3; m++) {
      final own = _charCost(m, points[i]);
      if (own >= _infinity) {
        continue;
      }
      if (i == 0) {
        cost[i][m] = header[m] + own;
        continue;
      }
      for (var p = 0; p < 3; p++) {
        final previous = cost[i - 1][p];
        final candidate = previous + (p == m ? 0 : header[m]) + own;
        if (previous < _infinity && candidate < cost[i][m]) {
          cost[i][m] = candidate;
          from[i][m] = p;
        }
      }
    }
  }
  final modes = List.filled(n, 0);
  if (n == 0) {
    return modes;
  }
  var best = 0;
  for (var m = 1; m < 3; m++) {
    best = cost[n - 1][m] < cost[n - 1][best] ? m : best;
  }
  for (var i = n - 1; i >= 0; i--) {
    modes[i] = best;
    best = from[i][best];
  }
  return modes;
}

Segment _makeRun(SegmentMode mode, List<int> run) => switch (mode) {
  SegmentMode.numeric => makeNumeric(run),
  SegmentMode.alphanumeric => makeAlphanumeric(run),
  _ => makeBytes(run),
};

/// Splits UTF-8 [bytes] (decoded as [points]) into numeric, alphanumeric and
/// byte segments for the version group of [version] (ADR 0005 rule 1).
List<Segment> segmentOptimally(
  List<int> bytes,
  List<CodePoint> points,
  int version,
) {
  final modes = _chooseModes(points, version);
  final segments = <Segment>[];
  var start = 0;
  var offset = 0;
  for (var i = 0; i < points.length; i++) {
    final end = offset + points[i].length;
    if (i + 1 == points.length || modes[i + 1] != modes[i]) {
      segments.add(_makeRun(_order[modes[i]], bytes.sublist(start, end)));
      start = end;
    }
    offset = end;
  }
  return segments;
}
