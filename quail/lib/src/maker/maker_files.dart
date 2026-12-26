import 'package:quail/src/maker/module_outline.dart';
import 'package:quail/src/reference/qr_code.dart';

String _mm(num v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

/// The merged outlines of [code] as an SVG document in millimetres,
/// [moduleMm] per module (ADR 0057): filled dark on light for vinyl and
/// print, or, with [cut], hairline red strokes and no fill, as laser
/// cutters expect.
String outlineSvg(
  QrCode code, {
  double moduleMm = 2,
  int quietZone = 4,
  bool cut = false,
}) {
  final side = (code.size + 2 * quietZone) * moduleMm;
  final d = StringBuffer();
  String point((int, int) p) =>
      '${_mm(p.$1 * moduleMm)} ${_mm(p.$2 * moduleMm)}';
  for (final loop in moduleOutlines(code, quietZone: quietZone)) {
    d.write('M${loop.map(point).join('L')}Z');
  }
  final paint = cut
      ? 'fill="none" stroke="#ff0000" stroke-width="0.01"'
      : 'fill="#000000" fill-rule="evenodd"';
  final s = _mm(side);
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" width="${s}mm" height="${s}mm" ',
    'viewBox="0 0 $s $s"><path $paint d="$d"/></svg>',
  ].join();
}

/// The merged outlines of [code] as an ASCII DXF (R12) of closed
/// polylines in millimetres, y up, [moduleMm] per module (ADR 0057).
String outlineDxf(QrCode code, {double moduleMm = 2, int quietZone = 4}) {
  final side = code.size + 2 * quietZone;
  final out = StringBuffer(
    '0\nSECTION\n2\nHEADER\n9\n\$INSUNITS\n70\n4\n0\nENDSEC\n'
    '0\nSECTION\n2\nENTITIES\n',
  );
  for (final loop in moduleOutlines(code, quietZone: quietZone)) {
    out.write('0\nPOLYLINE\n8\nQR\n66\n1\n70\n1\n');
    for (final (x, y) in loop) {
      out.write(
        '0\nVERTEX\n8\nQR\n10\n${_mm(x * moduleMm)}\n'
        '20\n${_mm((side - y) * moduleMm)}\n',
      );
    }
    out.write('0\nSEQEND\n8\nQR\n');
  }
  out.write('0\nENDSEC\n0\nEOF\n');
  return out.toString();
}
