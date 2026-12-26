import 'package:quail/src/colorin/qr_color_in_page.dart';

String _mm(num v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

/// [page] as a printable SVG document in millimetres, [moduleMm] a cell
/// (ADR 0081): a white sheet, the printed finder modules black, a light
/// grey grid over the symbol and a grey dot in each cell to colour, as
/// `colorInRaster` draws it.
String colorInSvg(QrColorInPage page, {double moduleMm = 8}) {
  final n = page.size;
  final q = page.quietZone;
  String at(num cells) => _mm((cells + q) * moduleMm);
  final filled = StringBuffer();
  final dots = StringBuffer();
  for (var y = 0; y < n; y++) {
    for (var x = 0; x < n; x++) {
      if (page.prefilled(x, y)) {
        filled.write(
          'M${at(x)} ${at(y)}h${_mm(moduleMm)}v${_mm(moduleMm)}'
          'h-${_mm(moduleMm)}z',
        );
      }
      if (page.marked(x, y)) {
        dots.write(
          '<circle cx="${at(x + 0.5)}" cy="${at(y + 0.5)}" '
          'r="${_mm(moduleMm * 0.1)}"/>',
        );
      }
    }
  }
  final grid = StringBuffer();
  for (var k = 0; k <= n; k++) {
    grid.write('M${at(k)} ${at(0)}V${at(n)}M${at(0)} ${at(k)}H${at(n)}');
  }
  final s = _mm((n + 2 * q) * moduleMm);
  final line = 'stroke="#c8c8c8" stroke-width="${_mm(moduleMm * 0.08)}"';
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" width="${s}mm" height="${s}mm" ',
    'viewBox="0 0 $s $s"><rect width="$s" height="$s" fill="#ffffff"/>',
    '<path fill="#000000" d="$filled"/>',
    '<path fill="none" $line d="$grid"/>',
    '<g fill="#bebebe">$dots</g></svg>',
  ].join();
}
