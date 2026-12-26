import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';
import 'package:quail_cli/src/label_parts.dart';
import 'package:quail_cli/src/sheet_template.dart';

const double _pt = 72 / 25.4;

String _f(double v) => v.toStringAsFixed(3);

String _pdfString(String s) {
  final latin = String.fromCharCodes(s.runes.map((r) => r < 256 ? r : 63));
  final escaped = latin
      .replaceAll(r'\', r'\\')
      .replaceAll('(', r'\(')
      .replaceAll(')', r'\)');
  return '($escaped)';
}

String _label(SheetLabel l, SheetTemplate t, int i, EccLevel ecc, int q) {
  final (ox, oy) = t.origin(i);
  final code = QrEncoder(options: EncodeOptions(ecc: ecc)).encode(l.data);
  final m = labelMetrics(t, l.lines.length);
  final unit = m.side / (code.size + 2 * q);
  final ops = StringBuffer('0 g ');
  for (final (x, y, w) in moduleRuns(code)) {
    ops.write(
      '${_f(ox + m.pad + (x + q) * unit)} ${_f(oy + m.pad + (y + q) * unit)} '
      '${_f(w * unit)} ${_f(unit)} re ',
    );
  }
  ops.write('f ');
  for (var k = 0; k < l.lines.length && m.maxChars > 0; k++) {
    ops.write(
      'BT /F1 ${_f(m.font)} Tf 1 0 0 -1 ${_f(ox + m.textX)} '
      '${_f(oy + m.pad + m.font * (1 + 1.25 * k))} Tm '
      '${_pdfString(fitLine(l.lines[k], m.maxChars))} Tj ET ',
    );
  }
  return ops.toString();
}

/// [labels] laid out on sheets of [t] as one PDF, a page per sheet, with
/// Helvetica text; characters outside Latin-1 print as `?` (ADR 0058).
/// [outlines] draws each label's edge for a test print.
Uint8List sheetPdf(
  List<SheetLabel> labels,
  SheetTemplate t, {
  EccLevel ecc = EccLevel.medium,
  int quietZone = 2,
  String title = '',
  bool outlines = false,
}) {
  final objects = PdfObjects();
  final font = objects.add(
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica '
    '/Encoding /WinAnsiEncoding >>',
  );
  final pageCount = (labels.length / t.perPage).ceil();
  final pagesId = objects.next + 2 * pageCount;
  final kids = <int>[];
  for (var p = 0; p < pageCount; p++) {
    final ops = StringBuffer('q ${_f(_pt)} 0 0 ${_f(-_pt)} 0 ')
      ..write('${_f(t.pageHeight * _pt)} cm ');
    for (
      var i = p * t.perPage;
      i < labels.length && i < (p + 1) * t.perPage;
      i++
    ) {
      ops.write(_label(labels[i], t, i, ecc, quietZone));
      final (x, y) = t.origin(i);
      ops.write(
        outlines
            ? '0.73 G 0.1 w ${_f(x)} ${_f(y)} ${_f(t.labelWidth)} '
                  '${_f(t.labelHeight)} re S '
            : '',
      );
    }
    ops.write('Q');
    final content = objects.add('<< >>', latin1.encode(ops.toString()));
    kids.add(
      objects.add(
        '<< /Type /Page /Parent $pagesId 0 R /MediaBox [0 0 '
        '${_f(t.pageWidth * _pt)} ${_f(t.pageHeight * _pt)}] '
        '/Contents $content 0 R /Resources << /Font << /F1 $font 0 R >> >> >>',
      ),
    );
  }
  objects.add(
    '<< /Type /Pages /Kids [${kids.map((k) => '$k 0 R').join(' ')}] '
    '/Count $pageCount >>',
  );
  final root = objects.add('<< /Type /Catalog /Pages $pagesId 0 R >>');
  final info = objects.add('<< /Title ${pdfText(title)} /Producer (quail) >>');
  return objects.build(root, info);
}
