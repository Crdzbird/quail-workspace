import 'dart:math' as math;

const int _one = 65536;

/// [points] as x, y pairs in the unit square at 65536 per side, for a
/// polygon outline (ADR 0021). With [fit] they are scaled and centred
/// into the square first. Throws an [ArgumentError] for fewer than 3 or
/// more than 512 points, or, without [fit], a point outside the square.
List<int> unitPoints(List<(double, double)> points, bool fit) {
  if (points.length < 3 || points.length > 512) {
    throw ArgumentError.value(points.length, 'points', 'must be 3 to 512');
  }
  final xs = points.map((p) => p.$1);
  final ys = points.map((p) => p.$2);
  final x0 = fit ? xs.reduce(math.min) : 0.0;
  final y0 = fit ? ys.reduce(math.min) : 0.0;
  final w = xs.reduce(math.max) - x0;
  final h = ys.reduce(math.max) - y0;
  final side = fit ? math.max(w, h) : 1.0;
  final ox = fit ? (side - w) / 2 : 0.0;
  final oy = fit ? (side - h) / 2 : 0.0;
  final out = <int>[];
  for (final (x, y) in points) {
    final u = (x - x0 + ox) / side;
    final v = (y - y0 + oy) / side;
    if (u < 0 || u > 1 || v < 0 || v > 1 || side <= 0) {
      throw ArgumentError.value(
        (x, y),
        'points',
        'must lie in the unit square',
      );
    }
    out.addAll([(u * _one).round(), (v * _one).round()]);
  }
  return out;
}

/// Whether [a] and [b] hold the same integers.
bool sameInts(List<int> a, List<int> b) =>
    a.length == b.length &&
    Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);

/// [exponent] when it is a supported squircle exponent (4, 6 or 8).
int squircleExponent(int exponent) => switch (exponent) {
  4 || 6 || 8 => exponent,
  _ => throw ArgumentError.value(exponent, 'exponent', 'must be 4, 6 or 8'),
};
