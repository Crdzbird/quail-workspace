import 'package:quail/src/tiling/qr_tile_pattern.dart';
import 'package:quail/src/tiling/tile_decor.dart';

String _n(num v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

String _tile(QrTilePattern p, double left, double top, int column) {
  final t = p.tile;
  final a = 0.45 * p.gap;
  final code = p.codes[column % p.codes.length];
  final start = p.gap / 2 + p.quietZone;
  final d = StringBuffer();
  for (var y = 0; y < code.size; y++) {
    for (var x = 0; x < code.size; x++) {
      if (code.isDark(x, y)) {
        d.write('M${_n(left + start + x)} ${_n(top + start + y)}h1v1h-1z');
      }
    }
  }
  final decor = StringBuffer();
  for (final (cx, cy, sx, sy) in [
    (0, 0, 1, 1),
    (t, 0, -1, 1),
    (0, t, 1, -1),
    (t, t, -1, -1),
  ]) {
    final (x, y) = (left + cx, top + cy);
    decor.write(
      'M${_n(x)} ${_n(y)}h${_n(sx * a)}l${_n(-sx * a)} ${_n(sy * a)}z',
    );
  }
  final dots = [
    for (final (x, y) in tileDots(t, p.gap))
      '<circle cx="${_n(left + x)}" cy="${_n(top + y)}" r="${_n(p.gap / 8)}"/>',
  ];
  return '<path d="$d"/><g fill="${_gray(p.decor)}"><path d="$decor"/>'
      '${dots.join()}</g>';
}

String _gray(int v) => '#${v.toRadixString(16).padLeft(2, '0') * 3}';

/// [pattern] as an SVG document, one unit a module (ADR 0091): a
/// `<pattern>` element holding one repeat of the tiles, white ground,
/// black modules and the grey decoration, filling a rectangle
/// [repeatsAcross] by [repeatsDown] repeats in size.
String tileSvg(
  QrTilePattern pattern, {
  int repeatsAcross = 2,
  int repeatsDown = 2,
}) {
  final (w, h, t) = (pattern.periodWidth, pattern.periodHeight, pattern.tile);
  final body = StringBuffer();
  for (var row = -1; row <= h ~/ t; row++) {
    final shift = pattern.tileAt(0, row * t + 0.5).left;
    for (var column = -1; column <= w ~/ t; column++) {
      final c = ((shift / t).floor() + column) % pattern.codes.length;
      body.write(_tile(pattern, shift + column * t, row * t.toDouble(), c));
    }
  }
  final (fw, fh) = (w * repeatsAcross, h * repeatsDown);
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $fw $fh">',
    '<defs><pattern id="quail-tiles" width="$w" height="$h" ',
    'patternUnits="userSpaceOnUse"><rect width="$w" height="$h" ',
    'fill="#ffffff"/>$body</pattern></defs>',
    '<rect width="$fw" height="$fh" fill="url(#quail-tiles)"/></svg>',
  ].join();
}
