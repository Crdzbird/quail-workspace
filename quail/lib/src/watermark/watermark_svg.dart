import 'package:quail/src/watermark/qr_watermark.dart';

String _n(double v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

/// [watermark] as an SVG document one unit per module (ADR 0078), [dark]
/// on [light] with a [quietZone] of modules, notches included.
String watermarkSvg(
  QrWatermark watermark, {
  int quietZone = 4,
  String dark = '#000000',
  String light = '#ffffff',
}) {
  final side = watermark.code.size + 2 * quietZone;
  final d = StringBuffer();
  for (final p in watermark.polygons(quietZone: quietZone)) {
    d.write('M${p.map((v) => '${_n(v.$1)} ${_n(v.$2)}').join('L')}Z');
  }
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $side $side">',
    '<rect width="$side" height="$side" fill="$light"/>',
    '<path fill="$dark" fill-rule="evenodd" d="$d"/></svg>',
  ].join();
}
