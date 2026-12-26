import 'dart:typed_data';

import 'package:quail/src/backup/backup_assembly.dart';
import 'package:quail/src/backup/qr_backup_code.dart';
import 'package:quail/src/reader/qr_read_result.dart';

/// Rebuilds files from the codes of paper backups (ADR 0082): give it
/// every code read from the scanned pages, in any order and with
/// repeats; it returns the file as soon as the codes read, with the
/// parity pages, determine it and its CRC-32 matches. Codes whose CRC
/// fails are counted in [rejected]; codes of other kinds are ignored.
final class QrBackupRestorer {
  /// Creates an empty restorer.
  factory() = QrBackupRestorer._;

  new _();

  final Map<(int, int, int, int, int, int, int), BackupAssembly> _backups = {};
  BackupAssembly? _last;

  /// Backup codes refused because their CRC or header did not check.
  int rejected = 0;

  /// Distinct codes kept for the backup that last received one.
  int get codes => _last?.codes ?? 0;

  /// Codes read again and ignored, for the backup that last received one.
  int get duplicates => _last?.duplicates ?? 0;

  /// Codes not read yet, as page and slot from 0, of the backup that last
  /// received one; the parity pages can stand in for some of them.
  List<(int, int)> get unread => _last?.unread ?? const [];

  /// Adds the payload of [result]; returns the file when it completes a
  /// backup, or null.
  Uint8List? add(QrReadResult result) => addBytes(result.rawBytes);

  /// Adds one code's [bytes]; returns the file when they complete a
  /// backup, or null.
  Uint8List? addBytes(List<int> bytes) {
    if (bytes.isEmpty || bytes.first != 0xBA) {
      return null;
    }
    final code = QrBackupCode.parse(bytes);
    if (code == null) {
      rejected++;
      return null;
    }
    final l = code.layout;
    final key = (
      code.id,
      code.fileCrc,
      l.length,
      l.chunkSize,
      l.perPage,
      l.groupPages,
      l.parityPages,
    );
    final assembly = _backups.putIfAbsent(key, () => BackupAssembly(code));
    _last = assembly;
    return assembly.add(code);
  }
}
