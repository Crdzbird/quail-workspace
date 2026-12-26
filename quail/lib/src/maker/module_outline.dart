import 'package:quail/src/reference/qr_code.dart';

/// A closed outline of grid points in modules.
typedef Outline = List<(int, int)>;

bool _dark(QrCode code, int x, int y) =>
    x >= 0 &&
    y >= 0 &&
    x < code.size &&
    y < code.size &&
    code.modules[y * code.size + x] == 1;

/// The outlines of the dark regions of [code], merged across shared module
/// edges, as closed loops of corners in modules offset by [quietZone]
/// (ADR 0057): outer edges run clockwise in screen coordinates, holes
/// counter-clockwise, and straight runs keep only their ends.
List<Outline> moduleOutlines(QrCode code, {int quietZone = 4}) {
  final next = <(int, int), List<(int, int)>>{};
  void edge((int, int) a, (int, int) b) => next.putIfAbsent(a, () => []).add(b);
  final n = code.size;
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      if (!_dark(code, x, y)) {
        continue;
      }
      if (!_dark(code, x, y - 1)) edge((x, y), (x + 1, y));
      if (!_dark(code, x + 1, y)) edge((x + 1, y), (x + 1, y + 1));
      if (!_dark(code, x, y + 1)) edge((x + 1, y + 1), (x, y + 1));
      if (!_dark(code, x - 1, y)) edge((x, y + 1), (x, y));
    }
  }
  final loops = <Outline>[];
  while (next.isNotEmpty) {
    final start = next.keys.first;
    final loop = <(int, int)>[start];
    var at = start;
    var from = start;
    while (true) {
      final options = next[at]!;
      final to = options.length == 1
          ? options.first
          : _rightmost(from, at, options);
      options.remove(to);
      if (options.isEmpty) {
        next.remove(at);
      }
      if (to == start) {
        break;
      }
      loop.add(to);
      (from, at) = (at, to);
    }
    loops.add(_simplify(loop, quietZone));
  }
  return loops;
}

(int, int) _rightmost(
  (int, int) from,
  (int, int) at,
  List<(int, int)> options,
) {
  final (dx, dy) = (at.$1 - from.$1, at.$2 - from.$2);
  return options.firstWhere(
    (o) => (o.$1 - at.$1, o.$2 - at.$2) == (-dy, dx),
    orElse: () => options.first,
  );
}

Outline _simplify(Outline loop, int q) {
  final out = <(int, int)>[];
  for (var i = 0; i < loop.length; i++) {
    final a = loop[(i - 1 + loop.length) % loop.length];
    final b = loop[i];
    final c = loop[(i + 1) % loop.length];
    final straight =
        (b.$1 - a.$1) * (c.$2 - b.$2) == (b.$2 - a.$2) * (c.$1 - b.$1);
    if (!straight) {
      out.add((b.$1 + q, b.$2 + q));
    }
  }
  return out;
}
