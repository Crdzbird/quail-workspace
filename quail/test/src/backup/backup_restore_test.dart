import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import 'backup_helpers.dart';

void main() {
  final data = testFile(1500, 3);
  final backup = QrPaperBackup.of(
    data,
    chunkSize: 120,
    perPage: 4,
    groupPages: 2,
  );

  test('a whole page lost, codes shuffled and repeated', () {
    for (var lost = 0; lost < backup.pages; lost++) {
      final codes = backupCodes(backup, skip: {lost})..shuffle(Random(lost));
      final restorer = QrBackupRestorer();
      expect(restore([...codes.take(3), ...codes], restorer), data);
      expect(restorer.duplicates, greaterThan(0));
    }
    expect(restore(backupCodes(backup, skip: {0, 1})), isNull);
    expect(restore(backupCodes(backup, skip: {0, 3})), data);
  });

  test('two parity pages survive two lost pages of a group', () {
    final big = testFile(5000, 8);
    final b = QrPaperBackup.of(
      big,
      chunkSize: 100,
      perPage: 6,
      groupPages: 3,
      parityPages: 2,
    );
    expect(b.pages, 15);
    expect(restore(backupCodes(b, skip: {0, 2, 6, 9})), big);
    expect(restore(backupCodes(b, skip: {0, 1, 2})), isNull);
  });

  test('a corrupted code is rejected by its CRC', () {
    final restorer = QrBackupRestorer();
    final codes = backupCodes(backup);
    final bad = Uint8List.fromList(codes[5])..[40] ^= 1;
    expect(QrBackupCode.parse(bad), isNull);
    expect(QrBackupCode.parse(codes[5])!.slot, 1);
    expect(restorer.addBytes(bad), isNull);
    expect(restorer.addBytes('https://example.com'.codeUnits), isNull);
    expect(restorer.addBytes(codes[0]), isNull);
    expect((restorer.rejected, restorer.codes), (1, 1));
    expect(restorer.unread, hasLength(20));
    expect(restore(codes.where((c) => c != codes[5]), restorer), data);
    expect(() => QrPaperBackup.of(Uint8List(0)), throwsArgumentError);
    expect(() => backup.code(4, 1), throwsRangeError);
  });
}
