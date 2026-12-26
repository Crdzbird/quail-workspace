import 'dart:typed_data';

import 'package:quail/src/backup/backup_parity.dart';
import 'package:quail/src/backup/qr_backup_code.dart';
import 'package:quail/src/backup/qr_backup_layout.dart';
import 'package:quail/src/stream/crc32.dart';

/// The codes read so far of one paper backup (ADR 0082), solved slot by
/// slot of each group once every slot has as many codes as data chunks.
final class BackupAssembly {
  /// An assembly for the backup of [first].
  factory(QrBackupCode first) = BackupAssembly._;

  new _(QrBackupCode first) : layout = first.layout, fileCrc = first.fileCrc;

  /// How the backup is laid out.
  final QrBackupLayout layout;

  /// CRC-32 of the file.
  final int fileCrc;

  final Map<int, Uint8List> _codes = {};

  /// Codes read once more and ignored.
  int duplicates = 0;

  /// Distinct codes kept.
  int get codes => _codes.length;

  /// Codes not read yet, as page and slot.
  List<(int, int)> get unread => [
    for (var p = 0; p < layout.pages; p++)
      for (var s = 0; s < layout.codesOn(p); s++)
        if (!_codes.containsKey(p * 256 + s)) (p, s),
  ];

  /// Whether the file was rebuilt.
  bool done = false;

  /// Adds [code]; returns the file when it completes it and the CRC-32
  /// matches, once.
  Uint8List? add(QrBackupCode code) {
    final key = code.page * 256 + code.slot;
    if (_codes.containsKey(key)) {
      duplicates++;
      return null;
    }
    _codes[key] = code.payload;
    final file = done || _solve(dry: true) == null ? null : _solve(dry: false);
    done = done || file != null;
    return file;
  }

  Uint8List? _solve({required bool dry}) {
    final l = layout;
    final file = Uint8List(dry ? 0 : l.chunks * l.chunkSize);
    for (var g = 0; g < l.groups; g++) {
      final first = g * (l.groupPages + l.parityPages);
      final k = l.dataIn(g);
      for (var s = 0; s < l.codesOn(first); s++) {
        final chunks = [for (var w = 0; w < k; w++) l.chunkOf(g, w, s)];
        final data = [
          for (var w = 0; w < k; w++)
            _codes[(first + w) * 256 + s] ??
                (chunks[w] < 0 ? Uint8List(l.chunkSize) : null),
        ];
        final parity = [
          for (var r = 0; r < l.parityPages; r++)
            _codes[(first + k + r) * 256 + s],
        ];
        final lost = data.where((d) => d == null).length;
        final solved = lost > parity.nonNulls.length
            ? null
            : (dry ? data : solveStripe(data, parity));
        if (solved == null) {
          return null;
        }
        if (dry) {
          continue;
        }
        for (var w = 0; w < k; w++) {
          if (chunks[w] >= 0) {
            file.setAll(chunks[w] * l.chunkSize, solved[w]!);
          }
        }
      }
    }
    if (dry) {
      return file;
    }
    final out = Uint8List.sublistView(file, 0, l.length);
    return crc32(out) == fileCrc ? out : null;
  }
}
