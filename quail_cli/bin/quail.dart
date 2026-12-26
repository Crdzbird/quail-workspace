import 'dart:io';

import 'package:quail_cli/quail_cli.dart';

/// `quail sheet ...`: label sheets from a CSV or a count.
Future<void> main(List<String> args) async {
  if (args.isEmpty || args.first != 'sheet') {
    stderr.writeln('usage: quail sheet [options]\n${sheetParser.usage}');
    exitCode = 64;
    return;
  }
  exitCode = await runSheet(args.sublist(1));
}
