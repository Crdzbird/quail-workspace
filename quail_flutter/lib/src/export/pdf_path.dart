import 'dart:ui';

import 'package:quail/quail.dart';

String _f(num v) => v is int ? '$v' : (v as double).toStringAsFixed(2);

/// The path operators of [layer]'s subpaths, one string per subpath, in
/// units; quadratic curves become cubic ones.
List<String> pdfSubpaths(QrPathLayer layer) {
  final out = <String>[];
  var s = StringBuffer();
  var p = 0;
  var (cx, cy) = (0, 0);
  (int, int) pt() => (layer.points[p++], layer.points[p++]);
  for (final v in layer.verbs) {
    switch (PathVerb.values[v]) {
      case PathVerb.move:
        if (s.isNotEmpty) {
          out.add(s.toString());
          s = StringBuffer();
        }
        (cx, cy) = pt();
        s.write('$cx $cy m ');
      case PathVerb.line:
        (cx, cy) = pt();
        s.write('$cx $cy l ');
      case PathVerb.quad:
        final (qx, qy) = pt();
        final (x, y) = pt();
        s.write(
          '${_f(cx + 2 / 3 * (qx - cx))} ${_f(cy + 2 / 3 * (qy - cy))} '
          '${_f(x + 2 / 3 * (qx - x))} ${_f(y + 2 / 3 * (qy - y))} $x $y c ',
        );
        (cx, cy) = (x, y);
      case PathVerb.cubic:
        final (ax, ay) = pt();
        final (bx, by) = pt();
        (cx, cy) = pt();
        s.write('$ax $ay $bx $by $cx $cy c ');
      case PathVerb.close:
        s.write('h ');
    }
  }
  if (s.isNotEmpty) {
    out.add(s.toString());
  }
  return out;
}

String _c(List<double> v) => '${v.map(_f).join(' ')} c';

/// A rounded rectangle [r] with corner [radius] as path operators.
String pdfRoundRect(Rect r, double radius) {
  final k = radius * 0.5523;
  final q = radius - k;
  final (l, t, rt, b) = (r.left, r.top, r.right, r.bottom);
  return [
    '${_f(l + radius)} ${_f(t)} m',
    '${_f(rt - radius)} ${_f(t)} l',
    _c([rt - q, t, rt, t + q, rt, t + radius]),
    '${_f(rt)} ${_f(b - radius)} l',
    _c([rt, b - q, rt - q, b, rt - radius, b]),
    '${_f(l + radius)} ${_f(b)} l',
    _c([l + q, b, l, b - q, l, b - radius]),
    '${_f(l)} ${_f(t + radius)} l',
    _c([l, t + q, l + q, t, l + radius, t]),
    'h ',
  ].join(' ');
}
