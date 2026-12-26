import 'dart:typed_data';

import 'package:quail/quail.dart';

/// A test file of [length] bytes.
Uint8List testFile(int length, int salt) =>
    Uint8List.fromList(List.generate(length, (i) => (i * 37 + salt) & 255));

/// The bytes of every code of [b], leaving out the pages in [skip].
List<List<int>> backupCodes(QrPaperBackup b, {Set<int> skip = const {}}) => [
  for (var p = 0; p < b.pages; p++)
    if (!skip.contains(p)) ...b.codesOn(p).map((c) => c.toBytes()),
];

/// The file restored from [codes] by [r] or a new restorer, or null.
Uint8List? restore(Iterable<List<int>> codes, [QrBackupRestorer? r]) {
  final restorer = r ?? QrBackupRestorer();
  Uint8List? file;
  for (final bytes in codes) {
    file ??= restorer.addBytes(bytes);
  }
  return file;
}
