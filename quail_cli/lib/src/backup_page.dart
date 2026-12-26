import 'package:quail/quail.dart';
import 'package:quail_cli/src/label_parts.dart';
import 'package:quail_cli/src/sheet_template.dart';

String _f(double v) => v.toStringAsFixed(3);

String _text(double x, double y, double size, String s) =>
    'BT /F1 ${_f(size)} Tf 1 0 0 -1 ${_f(x)} ${_f(y)} Tm ${pdfLatin(s)} Tj ET ';

/// PDF drawing operators, in millimetres from the top left, for [page]
/// of [b]: a header naming [name] and the codes at [ecc] in the cells of
/// [t], each with a caption (ADR 0082).
String backupPageOps(
  QrPaperBackup b,
  int page,
  SheetTemplate t,
  String name,
  EccLevel ecc,
) {
  final l = b.layout;
  final id = b.id.toRadixString(16).padLeft(8, '0').toUpperCase();
  final kind = l.isParity(page) ? 'parity' : 'data';
  final ops = StringBuffer()
    ..write(_text(12, 14, 4.2, 'quail paper backup: $name'))
    ..write(
      _text(
        12,
        20,
        3,
        'id $id, page ${page + 1} of ${l.pages} ($kind), '
        '${l.length} bytes, CRC-32 ${b.fileCrc.toRadixString(16)}',
      ),
    )
    ..write(
      _text(
        12,
        25,
        3,
        'Restore from scans in any order: quail restore '
        '<scans>. Up to ${l.parityPages} lost page(s) per group of '
        '${l.groupPages + l.parityPages} can be rebuilt.',
      ),
    );
  final side =
      (t.labelWidth < t.labelHeight - 5 ? t.labelWidth : t.labelHeight - 5) - 3;
  for (var s = 0; s < l.codesOn(page); s++) {
    final code = b.qrCode(page, s, ecc: ecc);
    final (ox, oy) = t.origin(s);
    final x0 = ox + (t.labelWidth - side) / 2;
    final unit = side / (code.size + 8);
    ops.write('0 g ');
    for (final (x, y, w) in moduleRuns(code)) {
      ops.write(
        '${_f(x0 + (x + 4) * unit)} ${_f(oy + (y + 4) * unit)} '
        '${_f(w * unit)} ${_f(unit)} re ',
      );
    }
    final caption = 'page ${page + 1} code ${s + 1}';
    ops.write('f ${_text(x0 + 4 * unit, oy + side + 2, 2.5, caption)}');
  }
  return ops.toString();
}
