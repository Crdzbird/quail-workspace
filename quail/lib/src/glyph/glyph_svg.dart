import 'package:quail/src/glyph/glyph_layout.dart';
import 'package:quail/src/glyph/qr_glyph.dart';
import 'package:quail/src/reference/qr_code.dart';

String _n(double v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

/// [code] drawn with [module] glyphs and [ball] finder balls as an SVG
/// document one unit per module (ADR 0050), [dark] on [light].
String glyphSvg(
  QrCode code,
  QrGlyph module, {
  QrGlyph? ball,
  int quietZone = 4,
  String dark = '#000000',
  String light = '#ffffff',
}) {
  final side = code.size + 2 * quietZone;
  final d = StringBuffer();
  for (final p in glyphPolygons(
    code,
    module,
    ball: ball,
    quietZone: quietZone,
  )) {
    d.write('M${p.map((v) => '${_n(v.$1)} ${_n(v.$2)}').join('L')}Z');
  }
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $side $side">',
    '<rect width="$side" height="$side" fill="$light"/>',
    '<path fill="$dark" fill-rule="evenodd" d="$d"/></svg>',
  ].join();
}
