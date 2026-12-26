import 'dart:convert';
import 'dart:io';

import 'package:quail/quail.dart';
import 'package:quail_cli/quail_cli.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(Quail.initialize);

  test('CSV follows RFC 4180', () {
    expect(parseCsv('a,b\r\n"x, y","say ""hi"""\n\n"two\nlines",z\n'), [
      ['a', 'b'],
      ['x, y', 'say "hi"'],
      ['two\nlines', 'z'],
    ]);
  });

  test('fields and numbers fill templates', () {
    expect(
      fillTemplate('{sku}-{n:4} {other}', {'sku': 'A1'}, 7),
      'A1-0007 {other}',
    );
  });

  test('built-in sheets fit their pages with even margins', () {
    for (final MapEntry(:key, value: t) in sheetTemplates.entries) {
      final (x, y) = t.origin(t.perPage - 1);
      final right = t.pageWidth - x - t.labelWidth;
      final bottom = t.pageHeight - y - t.labelHeight;
      expect(right, closeTo(t.left, 0.5), reason: key);
      expect(bottom, closeTo(t.top, 0.5), reason: key);
    }
  });

  test('sheets split into pages', () {
    final t = sheetTemplates['avery-l7160']!;
    final labels = [
      for (var i = 0; i < 30; i++) (data: 'item $i', lines: ['Item $i']),
    ];
    final svg = sheetSvg(labels, t, outlines: true);
    expect(svg, hasLength(2));
    expect('<rect '.allMatches(svg.first), hasLength(21));
    expect(svg.last, contains('>Item 29</text>'));
    final pdf = latin1.decode(sheetPdf(labels, t, title: 'stock.pdf'));
    expect(pdf, contains('/Count 2'));
    expect(pdf, contains('/BaseFont /Helvetica'));
    expect(pdf, contains('(Item 29) Tj'));
  });

  test('the command writes numbered labels', () async {
    final dir = await Directory.systemTemp.createTemp('quail_cli');
    final out = '${dir.path}/t.svg';
    final code = await runSheet([
      '--count',
      '3',
      '--data',
      'https://example.com/t/{n:3}',
      '--text',
      'Ticket {n:3}',
      '--out',
      out,
    ]);
    expect(code, 0);
    expect(await File(out).readAsString(), contains('>Ticket 003</text>'));
    await dir.delete(recursive: true);
  });
}
