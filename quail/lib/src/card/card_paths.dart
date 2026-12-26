import 'package:quail/src/api/path_verb.dart';
import 'package:quail/src/api/qr_path_layer.dart';

String _f(double v) => v.toStringAsFixed(3);

/// [layer] as path data scaled by [k] and moved by ([dx], [dy]): SVG
/// commands, or PDF operators with [pdf], where quadratic curves become
/// cubic ones.
String cardPath(
  QrPathLayer layer,
  double k,
  double dx,
  double dy, {
  bool pdf = false,
}) {
  final out = StringBuffer();
  var p = 0;
  var (cx, cy) = (0.0, 0.0);
  (double, double) pt() =>
      (dx + layer.points[p++] * k, dy + layer.points[p++] * k);
  String xy(double x, double y) => '${_f(x)} ${_f(y)}';
  for (final v in layer.verbs) {
    switch (PathVerb.values[v]) {
      case PathVerb.move:
        (cx, cy) = pt();
        out.write(pdf ? '${xy(cx, cy)} m ' : 'M${xy(cx, cy)} ');
      case PathVerb.line:
        (cx, cy) = pt();
        out.write(pdf ? '${xy(cx, cy)} l ' : 'L${xy(cx, cy)} ');
      case PathVerb.quad:
        final (qx, qy) = pt();
        final (x, y) = pt();
        out.write(
          pdf
              ? '${xy(cx + 2 / 3 * (qx - cx), cy + 2 / 3 * (qy - cy))} '
                    '${xy(x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y))} '
                    '${xy(x, y)} c '
              : 'Q${xy(qx, qy)} ${xy(x, y)} ',
        );
        (cx, cy) = (x, y);
      case PathVerb.cubic:
        final (ax, ay) = pt();
        final (bx, by) = pt();
        (cx, cy) = pt();
        out.write(
          pdf
              ? '${xy(ax, ay)} ${xy(bx, by)} ${xy(cx, cy)} c '
              : 'C${xy(ax, ay)} ${xy(bx, by)} ${xy(cx, cy)} ',
        );
      case PathVerb.close:
        out.write(pdf ? 'h ' : 'Z ');
    }
  }
  return out.toString();
}
