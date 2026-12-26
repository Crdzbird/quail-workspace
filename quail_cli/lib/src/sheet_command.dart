import 'dart:io';

import 'package:args/args.dart';
import 'package:quail/quail.dart';
import 'package:quail_cli/src/csv.dart';
import 'package:quail_cli/src/fill_template.dart';
import 'package:quail_cli/src/label_parts.dart';
import 'package:quail_cli/src/sheet_pdf.dart';
import 'package:quail_cli/src/sheet_svg.dart';
import 'package:quail_cli/src/templates.dart';

/// Options of `quail sheet`.
final ArgParser sheetParser = ArgParser()
  ..addOption('csv', help: 'CSV file with a header row.')
  ..addOption('count', help: 'Labels to make without a CSV.')
  ..addOption('data', help: 'Payload, with {column} and {n} fields.')
  ..addOption('text', defaultsTo: '', help: r'Label text; \n splits lines.')
  ..addOption(
    'template',
    defaultsTo: 'avery-l7160',
    allowed: sheetTemplates.keys,
  )
  ..addOption('out', defaultsTo: 'labels.pdf', help: 'A .pdf or .svg file.')
  ..addOption('start', defaultsTo: '1', help: 'First {n}.')
  ..addOption(
    'ecc',
    defaultsTo: 'medium',
    allowed: ['low', 'medium', 'quartile', 'high'],
  )
  ..addFlag('outlines', help: 'Draw label edges, for a test print.');

/// Runs `quail sheet` with [args]; returns the exit code (ADR 0058).
Future<int> runSheet(List<String> args) async {
  final o = sheetParser.parse(args);
  final data = o.option('data');
  if (data == null || (o.option('csv') == null && o.option('count') == null)) {
    stderr
      ..writeln('quail sheet --data <payload> (--csv <file> | --count <n>)')
      ..writeln(sheetParser.usage);
    return 64;
  }
  final rows = <Map<String, String>>[];
  final csv = o.option('csv');
  if (csv != null) {
    final table = parseCsv(await File(csv).readAsString());
    final head = table.first;
    for (final r in table.skip(1)) {
      rows.add({
        for (var i = 0; i < head.length; i++) head[i]: i < r.length ? r[i] : '',
      });
    }
  }
  if (csv == null) {
    rows.addAll(List.filled(int.parse(o.option('count')!), const {}));
  }
  final start = int.parse(o.option('start')!);
  final text = o.option('text')!.replaceAll(r'\n', '\n');
  final labels = <SheetLabel>[
    for (var i = 0; i < rows.length; i++)
      (
        data: fillTemplate(data, rows[i], start + i),
        lines: text.isEmpty
            ? <String>[]
            : fillTemplate(text, rows[i], start + i).split('\n'),
      ),
  ];
  final template = sheetTemplates[o.option('template')]!;
  final ecc = EccLevel.values.byName(o.option('ecc')!);
  final out = o.option('out')!;
  if (out.endsWith('.svg')) {
    final pages = sheetSvg(
      labels,
      template,
      ecc: ecc,
      outlines: o.flag('outlines'),
    );
    for (var p = 0; p < pages.length; p++) {
      final name = pages.length == 1
          ? out
          : out.replaceFirst(RegExp(r'\.svg$'), '-${p + 1}.svg');
      await File(name).writeAsString(pages[p]);
    }
  }
  if (!out.endsWith('.svg')) {
    await File(out).writeAsBytes(
      sheetPdf(
        labels,
        template,
        ecc: ecc,
        title: out.split(Platform.pathSeparator).last,
        outlines: o.flag('outlines'),
      ),
    );
  }
  final sheets = (labels.length / template.perPage).ceil();
  stdout.writeln('${labels.length} labels on $sheets sheets: $out');
  return 0;
}
