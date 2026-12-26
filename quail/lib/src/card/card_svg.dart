import 'package:quail/src/card/card_code.dart';
import 'package:quail/src/card/card_paths.dart';
import 'package:quail/src/card/card_text.dart';
import 'package:quail/src/card/qr_card_cell.dart';
import 'package:quail/src/card/qr_test_card.dart';

String _f(double v) => v.toStringAsFixed(3);

String _cell(QrTestCard card, QrCardCell cell) {
  final g = cardGeometry(cell);
  final o = card.codeOrigin(cell, g.widthModules * cell.moduleMm);
  final k = cell.moduleMm / 1024;
  final ink = (255 * (1 - cell.contrast)).round();
  final filter = cell.blurMm > 0 ? ' filter="url(#${cell.id})"' : '';
  final paths = StringBuffer();
  for (final layer in g.layers) {
    paths.write(
      '<path d="${cardPath(layer, k, o.x, o.y).trim()}"'
      '${layer.nonZero ? '' : ' fill-rule="evenodd"'}/>',
    );
  }
  return '<g fill="rgb($ink,$ink,$ink)"$filter>$paths</g>\n';
}

/// [card] as an A4 SVG document in millimetres (ADR 0083): vector codes,
/// printed blur as Gaussian filters, a heading per row and a caption
/// under each code.
String testCardSvg(QrTestCard card) {
  final (w, h) = (_f(card.widthMm), _f(card.heightMm));
  final out = StringBuffer(
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<svg xmlns="http://www.w3.org/2000/svg" width="${w}mm" '
    'height="${h}mm" viewBox="0 0 $w $h">\n<defs>\n',
  );
  for (final c in card.cells.where((c) => c.blurMm > 0)) {
    out.write(
      '<filter id="${c.id}" x="-0.2" y="-0.2" width="1.4" '
      'height="1.4"><feGaussianBlur stdDeviation="${_f(c.blurMm)}"/></filter>\n',
    );
  }
  out.write(
    '</defs>\n<rect width="$w" height="$h" fill="#fff"/>\n'
    '<g font-family="Helvetica, Arial, sans-serif">\n',
  );
  cardLabels(card, (x, y, size, text, mid) {
    out.write(
      '<text x="${_f(x)}" y="${_f(y)}" font-size="$size"'
      '${mid ? ' text-anchor="middle"' : ''}>$text</text>\n',
    );
  });
  out.write('</g>\n');
  for (final c in card.cells) {
    out.write(_cell(card, c));
  }
  return (out..write('</svg>\n')).toString();
}
