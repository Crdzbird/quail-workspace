import 'dart:typed_data';

int _key(int r, int g, int b) => (r >> 3) << 10 | (g >> 3) << 5 | b >> 3;

/// A palette of at most 256 colours for RGBA [frames] (ADR 0059): the most
/// common colours at 5 bits per channel, each the mean of its pixels; and
/// the frames as palette indexes, every pixel mapped to its nearest entry.
(Uint8List palette, List<Uint8List> indexed) gifPalette(
  List<Uint8List> frames,
) {
  final counts = <int, (int, int, int, int)>{};
  for (final f in frames) {
    for (var i = 0; i < f.length; i += 4) {
      final k = _key(f[i], f[i + 1], f[i + 2]);
      final (n, r, g, b) = counts[k] ?? (0, 0, 0, 0);
      counts[k] = (n + 1, r + f[i], g + f[i + 1], b + f[i + 2]);
    }
  }
  final top = counts.values.toList()..sort((a, b) => b.$1.compareTo(a.$1));
  final colors = [
    for (final (n, r, g, b) in top.take(256)) (r ~/ n, g ~/ n, b ~/ n),
  ];
  final palette = Uint8List(256 * 3);
  for (var i = 0; i < colors.length; i++) {
    palette
      ..[3 * i] = colors[i].$1
      ..[3 * i + 1] = colors[i].$2
      ..[3 * i + 2] = colors[i].$3;
  }
  final nearest = <int, int>{};
  int lookup(int r, int g, int b) => nearest[_key(r, g, b)] ??= () {
    var best = 0;
    var bestD = 1 << 30;
    for (var i = 0; i < colors.length; i++) {
      final (pr, pg, pb) = colors[i];
      final d = (pr - r) * (pr - r) + (pg - g) * (pg - g) + (pb - b) * (pb - b);
      if (d < bestD) {
        (best, bestD) = (i, d);
      }
    }
    return best;
  }();
  return (
    palette,
    [
      for (final f in frames)
        Uint8List.fromList([
          for (var i = 0; i < f.length; i += 4)
            lookup(f[i], f[i + 1], f[i + 2]),
        ]),
    ],
  );
}
