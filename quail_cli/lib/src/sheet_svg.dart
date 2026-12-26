import 'package:quail/quail.dart';
import 'package:quail_cli/src/label_parts.dart';
import 'package:quail_cli/src/sheet_template.dart';

String _n(double v) => v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');

String _esc(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

String _label(SheetLabel l, SheetTemplate t, EccLevel ecc, int q) {
  final code = QrEncoder(options: EncodeOptions(ecc: ecc)).encode(l.data);
  final m = labelMetrics(t, l.lines.length);
  final unit = m.side / (code.size + 2 * q);
  final d = StringBuffer();
  for (final (x, y, w) in moduleRuns(code)) {
    d.write(
      'M${_n(m.pad + (x + q) * unit)} ${_n(m.pad + (y + q) * unit)}'
      'h${_n(w * unit)}v${_n(unit)}h${_n(-w * unit)}z',
    );
  }
  final text = StringBuffer();
  for (var i = 0; i < l.lines.length && m.maxChars > 0; i++) {
    text.write(
      '<text x="${_n(m.textX)}" y="${_n(m.pad + m.font * (1 + 1.25 * i))}" '
      'font-size="${_n(m.font)}">${_esc(fitLine(l.lines[i], m.maxChars))}'
      '</text>',
    );
  }
  return '<path d="$d"/>$text';
}

/// [labels] laid out on sheets of [t] as SVG documents, one per page, in
/// millimetres (ADR 0058); [outlines] draws each label's edge for a test
/// print.
List<String> sheetSvg(
  List<SheetLabel> labels,
  SheetTemplate t, {
  EccLevel ecc = EccLevel.medium,
  int quietZone = 2,
  bool outlines = false,
}) {
  final pages = <String>[];
  for (var p = 0; p * t.perPage < labels.length; p++) {
    final body = StringBuffer();
    for (
      var i = p * t.perPage;
      i < labels.length && i < (p + 1) * t.perPage;
      i++
    ) {
      final (x, y) = t.origin(i);
      body
        ..write('<g transform="translate(${_n(x)} ${_n(y)})">')
        ..write(_label(labels[i], t, ecc, quietZone));
      if (outlines) {
        body.write(
          '<rect width="${_n(t.labelWidth)}" height="${_n(t.labelHeight)}" '
          'fill="none" stroke="#bbbbbb" stroke-width="0.1"/>',
        );
      }
      body.write('</g>');
    }
    final (w, h) = (_n(t.pageWidth), _n(t.pageHeight));
    pages.add(
      '<svg xmlns="http://www.w3.org/2000/svg" width="${w}mm" '
      'height="${h}mm" viewBox="0 0 $w $h" '
      'font-family="Helvetica, Arial, sans-serif">$body</svg>',
    );
  }
  return pages;
}
