import 'package:quail/src/simulate/gray.dart';

/// A finder pattern's centre and module size, in pixels.
typedef FinderSpot = ({double x, double y, double module});

bool _ratio(List<int> runs) {
  final unit = runs.reduce((a, b) => a + b) / 7;
  const want = [1, 1, 3, 1, 1];
  var ok = unit >= 1;
  for (var i = 0; i < 5; i++) {
    ok = ok && (runs[i] - want[i] * unit).abs() <= unit * (i == 2 ? 1.2 : 0.6);
  }
  return ok;
}

bool _solid(Gray g, double x, double y, double u, int t, int margin) {
  double at(int i, int j) => sample(g, x + 0.5 + i * u, y + 0.5 + j * u);
  const dark = [(0, 0), (1, 0), (-1, 0), (0, 1), (0, -1), (3, 0), (-3, 0)];
  const light = [(2, 0), (-2, 0), (0, 2), (0, -2)];
  return dark.every((d) => at(d.$1, d.$2) < t - margin) &&
      light.every((d) => at(d.$1, d.$2) > t + margin) &&
      at(0, 3) < t - margin &&
      at(0, -3) < t - margin;
}

List<int> _down(Gray g, int x, int y, int t) {
  bool dark(int j) => g.px[j * g.w + x] < t;
  int count(int from, int step, {required bool want}) {
    var c = 0;
    for (
      var j = from;
      j >= 0 && j < g.h && c < 400 && dark(j) == want;
      j += step
    ) {
      c++;
    }
    return c;
  }

  final up = count(y, -1, want: true);
  final upLight = count(y - up, -1, want: false);
  final upDark = count(y - up - upLight, -1, want: true);
  final down = count(y + 1, 1, want: true);
  final downLight = count(y + 1 + down, 1, want: false);
  final downDark = count(y + 1 + down + downLight, 1, want: true);
  return [upDark, upLight, up + down, downLight, downDark, y - up];
}

/// The finder patterns in [g] (dark, light, a dark centre three modules
/// wide, light, dark: 1:1:3:1:1 across and down) with [threshold] the
/// gray level between ink and paper, scanning every second row; each ring
/// must clear the threshold by [margin] gray levels (ADR 0074).
List<FinderSpot> findFinders(Gray g, int threshold, int margin) {
  final found = <FinderSpot>[];
  for (var y = 0; y < g.h; y += 2) {
    final runs = <int>[];
    var dark = false;
    for (var x = 0; x <= g.w; x++) {
      final now = x < g.w && g.px[y * g.w + x] < threshold;
      if (x > 0 && now == dark) {
        runs.last++;
        continue;
      }
      final last5 = runs.length >= 5 ? runs.sublist(runs.length - 5) : null;
      if (dark && last5 != null && _ratio(last5)) {
        final cx = x - last5[4] - last5[3] - (last5[2] + 1) ~/ 2;
        final v = _down(g, cx, y, threshold);
        final unit = last5.reduce((a, b) => a + b) / 7;
        final cy = v[5] + v[2] / 2;
        final near = found.any(
          (f) => (f.x - cx).abs() < 3 * unit && (f.y - cy).abs() < 3 * unit,
        );
        if (!near &&
            _ratio(v.sublist(0, 5)) &&
            _solid(g, cx * 1.0, cy, unit, threshold, margin)) {
          found.add((x: cx.toDouble(), y: cy, module: unit));
        }
      }
      runs.add(1);
      dark = now;
    }
  }
  return found;
}
