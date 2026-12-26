import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:quail/quail.dart';
import 'package:quail_cli/src/backup_pdf.dart';

/// Options of `quail backup`.
final ArgParser backupParser = ArgParser()
  ..addOption('out', defaultsTo: 'backup.pdf', help: 'The PDF to write.')
  ..addOption('codes', help: 'Also write the codes as base64 lines here.')
  ..addOption('chunk', defaultsTo: '300', help: 'File bytes per code.')
  ..addOption('columns', defaultsTo: '3', help: 'Codes across a page.')
  ..addOption('rows', defaultsTo: '4', help: 'Codes down a page.')
  ..addOption('group', defaultsTo: '4', help: 'Data pages per group.')
  ..addOption('parity', defaultsTo: '1', help: 'Parity pages per group.')
  ..addOption(
    'ecc',
    defaultsTo: 'medium',
    allowed: ['low', 'medium', 'quartile', 'high'],
  );

/// Runs `quail backup <file>` with [args]: writes the file as a PDF of
/// pages of codes with parity pages; returns the exit code (ADR 0082).
Future<int> runBackup(List<String> args) async {
  final o = backupParser.parse(args);
  if (o.rest.length != 1) {
    stderr
      ..writeln('quail backup <file> [options]')
      ..writeln(backupParser.usage);
    return 64;
  }
  final path = o.rest.single;
  final columns = int.parse(o.option('columns')!);
  final backup = QrPaperBackup.of(
    await File(path).readAsBytes(),
    chunkSize: int.parse(o.option('chunk')!),
    perPage: columns * int.parse(o.option('rows')!),
    groupPages: int.parse(o.option('group')!),
    parityPages: int.parse(o.option('parity')!),
  );
  final out = o.option('out')!;
  await File(out).writeAsBytes(
    backupPdf(
      backup,
      name: path.split(Platform.pathSeparator).last,
      ecc: EccLevel.values.byName(o.option('ecc')!),
      columns: columns,
    ),
  );
  final codes = o.option('codes');
  if (codes != null) {
    await File(codes).writeAsString(
      [
        for (var p = 0; p < backup.pages; p++)
          for (final c in backup.codesOn(p)) base64.encode(c.toBytes()),
      ].join('\n'),
    );
  }
  final l = backup.layout;
  stdout.writeln(
    '${l.length} bytes on ${l.pages} pages (${l.pages - l.dataPages} '
    'parity): $out',
  );
  return 0;
}
