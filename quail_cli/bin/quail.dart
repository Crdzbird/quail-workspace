import 'dart:io';

import 'package:quail_cli/quail_cli.dart';

/// `quail sheet ...` makes label sheets from a CSV or a count;
/// `quail backup <file>` and `quail restore <scans>` make and read paper
/// backups.
Future<void> main(List<String> args) async {
  final command = args.isEmpty ? '' : args.first;
  final run = switch (command) {
    'sheet' => runSheet,
    'backup' => runBackup,
    'restore' => runRestore,
    _ => null,
  };
  if (run == null) {
    stderr.writeln(
      'usage: quail sheet [options] | backup <file> | restore <scans>\n'
      'sheet options:\n${sheetParser.usage}',
    );
    exitCode = 64;
    return;
  }
  exitCode = await run(args.sublist(1));
}
