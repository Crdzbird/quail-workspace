import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/src/card/card_code.dart';
import 'package:quail/src/card/card_paths.dart';
import 'package:quail/src/card/card_text.dart';
import 'package:quail/src/card/cell_print.dart';
import 'package:quail/src/card/qr_card_cell.dart';
import 'package:quail/src/card/qr_test_card.dart';
import 'package:quail/src/pdf/pdf_objects.dart';

const double _pt = 72 / 25.4;
const double _imagePxPerMm = 12;

String _f(double v) => v.toStringAsFixed(3);

String _vector(QrTestCard card, QrCardCell cell) {
  final g = cardGeometry(cell);
  final o = card.codeOrigin(cell, g.widthModules * cell.moduleMm);
  final ops = StringBuffer('${_f(1 - cell.contrast)} g ');
  for (final layer in g.layers) {
    final path = cardPath(layer, cell.moduleMm / 1024, o.x, o.y, pdf: true);
    ops.write('$path${layer.nonZero ? 'f' : 'f*'} ');
  }
  return ops.toString();
}

String _image(QrTestCard card, QrCardCell cell, int width, int id) {
  final side = width / _imagePxPerMm;
  final o = card.codeOrigin(cell, side);
  return 'q ${_f(side)} 0 0 ${_f(-side)} ${_f(o.x)} ${_f(o.y + side)} cm '
      '/Im$id Do Q ';
}

/// [card] as a one page A4 PDF (ADR 0083): vector codes in grey ink by
/// contrast, the printed blur cells as greyscale images of 12 pixels per
/// millimetre, and the headings and captions in Helvetica.
Uint8List testCardPdf(QrTestCard card) {
  final objects = PdfObjects();
  final font = objects.add(
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica '
    '/Encoding /WinAnsiEncoding >>',
  );
  final ops = StringBuffer('q ${_f(_pt)} 0 0 ${_f(-_pt)} 0 ')
    ..write('${_f(card.heightMm * _pt)} cm ');
  final images = StringBuffer();
  for (final c in card.cells) {
    if (c.blurMm <= 0) {
      ops.write(_vector(card, c));
      continue;
    }
    final g = printCell(c, pxPerMm: _imagePxPerMm);
    final id = objects.add(
      '<< /Type /XObject /Subtype /Image /Width ${g.w} /Height ${g.h} '
      '/ColorSpace /DeviceGray /BitsPerComponent 8 >>',
      g.px,
    );
    images.write('/Im$id $id 0 R ');
    ops.write(_image(card, c, g.w, id));
  }
  ops.write('0 g ');
  cardLabels(card, (x, y, size, text, mid) {
    final left = mid ? x - text.length * size * 0.26 : x;
    ops.write(
      'BT /F1 ${_f(size)} Tf 1 0 0 -1 ${_f(left)} ${_f(y)} Tm ($text) Tj ET ',
    );
  });
  final content = objects.add('<< >>', latin1.encode('${ops}Q'));
  final pages = objects.next + 1;
  final page = objects.add(
    '<< /Type /Page /Parent $pages 0 R /MediaBox [0 0 '
    '${_f(card.widthMm * _pt)} ${_f(card.heightMm * _pt)}] /Contents '
    '$content 0 R /Resources << /Font << /F1 $font 0 R >> /XObject << '
    '$images>> >> >>',
  );
  objects.add('<< /Type /Pages /Kids [$page 0 R] /Count 1 >>');
  final root = objects.add('<< /Type /Catalog /Pages $pages 0 R >>');
  final title = pdfText(cardTitle);
  final info = objects.add('<< /Title $title /Producer (quail) >>');
  return objects.build(root, info);
}
