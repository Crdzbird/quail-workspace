import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:args/args.dart';
import 'package:quail/quail.dart';
import 'package:quail_cli/src/png_frame.dart';

/// Options of `quail restore`.
final ArgParser restoreParser = ArgParser()
  ..addOption('out', defaultsTo: 'restored.bin', help: 'The file to write.');

List<List<int>> _codesIn(String path, Uint8List bytes) {
  if (path.toLowerCase().endsWith('.png')) {
    final page = decodeFrame(
      pngFrame(bytes),
      pipeline: QrReadPipeline.stillImage,
    );
    return [for (final r in page.results) r.rawBytes];
  }
  return [
    for (final line in utf8.decode(bytes).split('\n'))
      if (line.trim().isNotEmpty) base64.decode(line.trim()),
  ];
}

/// Runs `quail restore <scans>` with [args]: reads every code from PNG
/// scans of a paper backup, or from text files of base64 codes, one per
/// line, in any order, and writes the restored file; returns the exit
/// code (ADR 0082).
Future<int> runRestore(List<String> args) async {
  final o = restoreParser.parse(args);
  if (o.rest.isEmpty) {
    stderr
      ..writeln('quail restore <scan.png | codes.txt>... [options]')
      ..writeln(restoreParser.usage);
    return 64;
  }
  final restorer = QrBackupRestorer();
  Uint8List? file;
  var read = 0;
  for (final path in o.rest) {
    final codes = _codesIn(path, await File(path).readAsBytes());
    read += codes.length;
    for (final c in codes) {
      file ??= restorer.addBytes(c);
    }
  }
  stdout.writeln(
    '$read codes read, ${restorer.rejected} rejected by their CRC',
  );
  if (file == null) {
    final pages = {for (final (p, _) in restorer.unread) p + 1};
    stderr.writeln('Not enough codes; unread codes on pages $pages.');
    return 1;
  }
  final out = o.option('out')!;
  await File(out).writeAsBytes(file);
  stdout.writeln('${file.length} bytes restored: $out');
  return 0;
}
