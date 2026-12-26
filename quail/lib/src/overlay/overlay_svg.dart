import 'package:quail/src/overlay/qr_overlay_code.dart';

/// [share] (1 or 2) of [overlay] as an SVG document one unit per subpixel
/// (ADR 0085), for printing on film: no background, one black path of
/// the subpixels, each row's runs merged, and the alignment marks.
/// [subpixelMm] sets the printed size of a subpixel in millimetres.
String overlaySvg(QrOverlayCode overlay, int share, {double subpixelMm = 0.5}) {
  final side = overlay.side;
  final d = StringBuffer();
  for (var y = 0; y < side; y++) {
    var x = 0;
    while (x < side) {
      if (!overlay.isBlack(share, x, y)) {
        x++;
        continue;
      }
      final start = x;
      while (x < side && overlay.isBlack(share, x, y)) {
        x++;
      }
      d.write('M$start ${y}h${x - start}v1h-${x - start}z');
    }
  }
  final mm = side * subpixelMm;
  const ns = 'http://www.w3.org/2000/svg';
  return '<svg xmlns="$ns" width="${mm}mm" height="${mm}mm" '
      'viewBox="0 0 $side $side"><path fill="#000000" d="$d"/></svg>';
}
