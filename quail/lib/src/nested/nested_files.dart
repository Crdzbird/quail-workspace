import 'dart:typed_data';

import 'package:quail/src/api/qr_raster.dart';

String _mm(double v) =>
    v.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');

/// The points where [dark] holds, for a symbol of [size] modules, at
/// [pixelsPerModule] with a [quietZone] of modules, two by two samples a
/// pixel, as 8-bit gray (ADR 0071).
QrRaster nestedRaster(
  bool Function(double x, double y) dark,
  int size,
  int pixelsPerModule,
  int quietZone,
) {
  final w = (size + 2 * quietZone) * pixelsPerModule;
  final gray = Uint8List(w * w);
  for (var y = 0; y < w; y++) {
    for (var x = 0; x < w; x++) {
      var light = 0;
      for (var j = 0; j < 2; j++) {
        for (var i = 0; i < 2; i++) {
          final mx = (x + (i + 0.5) / 2) / pixelsPerModule - quietZone;
          final my = (y + (j + 0.5) / 2) / pixelsPerModule - quietZone;
          light += dark(mx, my) ? 0 : 1;
        }
      }
      gray[y * w + x] = light * 255 ~/ 4;
    }
  }
  return QrRaster(width: w, height: w, gray: gray);
}

/// [runs] (left, top, width, height in modules) of a symbol of [size]
/// modules as an SVG document in millimetres, [moduleMm] per module, with
/// a [quietZone] of modules (ADR 0071).
String nestedSvg(
  List<(double, double, double, double)> runs,
  int size,
  double moduleMm,
  int quietZone,
) {
  final d = StringBuffer();
  for (final (x, y, w, h) in runs) {
    final (l, t) = ((x + quietZone) * moduleMm, (y + quietZone) * moduleMm);
    d
      ..write('M${_mm(l)} ${_mm(t)}h${_mm(w * moduleMm)}')
      ..write('v${_mm(h * moduleMm)}h${_mm(-w * moduleMm)}Z');
  }
  final s = _mm((size + 2 * quietZone) * moduleMm);
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" width="${s}mm" height="${s}mm" ',
    'viewBox="0 0 $s $s"><path fill="#000000" d="$d"/></svg>',
  ].join();
}
