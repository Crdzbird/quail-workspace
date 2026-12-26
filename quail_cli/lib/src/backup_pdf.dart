import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:quail/internal.dart';
import 'package:quail/quail.dart';
import 'package:quail_cli/src/backup_page.dart';
import 'package:quail_cli/src/sheet_template.dart';

const double _pt = 72 / 25.4;

String _f(double v) => v.toStringAsFixed(3);

/// [backup] as a print-ready A4 PDF, a page per backup page (ADR 0082):
/// a header with [name], the backup id, page and restore hint, then the
/// page's codes at [ecc] in a grid of [columns], each with a 4 module
/// quiet zone and a caption, laid out as a label sheet (ADR 0058), the
/// page contents compressed with Flate.
Uint8List backupPdf(
  QrPaperBackup backup, {
  String name = '',
  EccLevel ecc = EccLevel.medium,
  int columns = 3,
}) {
  final rows = (backup.layout.perPage + columns - 1) ~/ columns;
  final t = SheetTemplate(
    pageWidth: 210,
    pageHeight: 297,
    columns: columns,
    rows: rows,
    labelWidth: 186 / columns,
    labelHeight: 255 / rows,
    left: 12,
    top: 30,
    pitchX: 186 / columns,
    pitchY: 255 / rows,
  );
  final objects = PdfObjects();
  final font = objects.add(
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica '
    '/Encoding /WinAnsiEncoding >>',
  );
  final pagesId = objects.next + 2 * backup.pages;
  final kids = <int>[];
  for (var p = 0; p < backup.pages; p++) {
    final ops =
        'q ${_f(_pt)} 0 0 ${_f(-_pt)} 0 ${_f(297 * _pt)} cm '
        '${backupPageOps(backup, p, t, name, ecc)}Q';
    final content = objects.add(
      '<< /Filter /FlateDecode >>',
      Uint8List.fromList(zlib.encode(latin1.encode(ops))),
    );
    kids.add(
      objects.add(
        '<< /Type /Page /Parent $pagesId 0 R /MediaBox [0 0 '
        '${_f(210 * _pt)} ${_f(297 * _pt)}] /Contents $content 0 R '
        '/Resources << /Font << /F1 $font 0 R >> >> >>',
      ),
    );
  }
  objects.add(
    '<< /Type /Pages /Kids [${kids.map((k) => '$k 0 R').join(' ')}] '
    '/Count ${backup.pages} >>',
  );
  final root = objects.add('<< /Type /Catalog /Pages $pagesId 0 R >>');
  final info = objects.add('<< /Title ${pdfText(name)} /Producer (quail) >>');
  return objects.build(root, info);
}
