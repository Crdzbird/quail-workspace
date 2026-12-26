import 'dart:typed_data';

import 'package:meta/meta.dart';
import 'package:quail/src/backup/backup_header.dart';
import 'package:quail/src/backup/qr_backup_layout.dart';

/// One code of a paper backup (ADR 0082): a 28-byte header and one
/// chunk of file data or parity. The header starts with the marker 0xBA,
/// never the first byte of UTF-8 text, and the format version 1, then
/// big-endian the backup [id] (4 bytes), [page] (2), [slot] (1), the page
/// count (2), the [layout]'s codes per page (1), data and parity pages per
/// group (1 each), chunk size (2) and file length (4), the file's CRC-32
/// [fileCrc] (4) and last the CRC-32 of everything before it and of the
/// payload (4), which rejects a misread or damaged code.
@immutable
final class QrBackupCode {
  /// Creates a code.
  const factory({
    required int id,
    required int page,
    required int slot,
    required QrBackupLayout layout,
    required int fileCrc,
    required Uint8List payload,
  }) = QrBackupCode._;

  const new _({
    required this.id,
    required this.page,
    required this.slot,
    required this.layout,
    required this.fileCrc,
    required this.payload,
  });

  /// Header bytes before the payload.
  static const int headerBytes = backupHeaderBytes;

  /// The code in [bytes], or null when they are not a backup code or its
  /// CRC does not match.
  static QrBackupCode? parse(List<int> bytes) => parseBackupCode(bytes);

  /// The backup this code belongs to.
  final int id;

  /// The page, from 0.
  final int page;

  /// The code's place on its page, from 0.
  final int slot;

  /// How the backup is laid out.
  final QrBackupLayout layout;

  /// CRC-32 of the whole file.
  final int fileCrc;

  /// One chunk of the file, or of parity.
  final Uint8List payload;

  /// Whether the code holds parity rather than file data.
  bool get isParity => layout.isParity(page);

  /// The code as bytes, header first.
  Uint8List toBytes() => backupCodeBytes(this);
}
