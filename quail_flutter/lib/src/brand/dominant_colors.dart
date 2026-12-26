import 'dart:ui';

double _saturation(Color c) {
  final hi = [c.r, c.g, c.b].reduce((a, b) => a > b ? a : b);
  final lo = [c.r, c.g, c.b].reduce((a, b) => a < b ? a : b);
  return hi == 0 ? 0 : (hi - lo) / hi;
}

/// The most common colours among [pixels], strongest first: pixels fall
/// into 4 bit per channel buckets, each bucket counts its pixels weighted
/// up by saturation, and near whites are skipped.
List<Color> dominantColors(List<Color> pixels, {int count = 4}) {
  final buckets = <int, (double, double, double, double)>{};
  for (final c in pixels) {
    if (c.r > 0.92 && c.g > 0.92 && c.b > 0.92) {
      continue;
    }
    final key =
        ((c.r * 15).round() << 8) |
        ((c.g * 15).round() << 4) |
        (c.b * 15).round();
    final (n, r, g, b) = buckets[key] ?? (0.0, 0.0, 0.0, 0.0);
    buckets[key] = (n + 1, r + c.r, g + c.g, b + c.b);
  }
  final ranked = buckets.values.toList()
    ..sort((a, b) {
      double score((double, double, double, double) e) =>
          e.$1 *
          (1 +
              2 *
                  _saturation(
                    Color.from(
                      alpha: 1,
                      red: e.$2 / e.$1,
                      green: e.$3 / e.$1,
                      blue: e.$4 / e.$1,
                    ),
                  ));
      return score(b).compareTo(score(a));
    });
  return [
    for (final (n, r, g, b) in ranked.take(count))
      Color.from(alpha: 1, red: r / n, green: g / n, blue: b / n),
  ];
}
