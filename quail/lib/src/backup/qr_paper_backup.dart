import 'dart:typed_data';

import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/backup/backup_parity.dart';
import 'package:quail/src/backup/qr_backup_code.dart';
import 'package:quail/src/backup/qr_backup_layout.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/stream/crc32.dart';

/// A file as pages of codes to print, with parity pages so it restores
/// from scans with whole pages lost (ADR 0082); collect the codes read
/// from the scans, in any order, with `QrBackupRestorer`.
final class QrPaperBackup {
  /// Prepares [data] in chunks of [chunkSize] bytes, [perPage] codes a
  /// page, and after every [groupPages] data pages [parityPages] parity
  /// pages. [id] tells backups apart; it defaults to the file's CRC-32.
  factory of(
    Uint8List data, {
    int? id,
    int chunkSize = 300,
    int perPage = 12,
    int groupPages = 4,
    int parityPages = 1,
  }) {
    final layout = QrBackupLayout(
      length: data.length,
      chunkSize: chunkSize,
      perPage: perPage,
      groupPages: groupPages,
      parityPages: parityPages,
    );
    if (!layout.valid) {
      throw ArgumentError('No paper backup fits these sizes.');
    }
    final padded = Uint8List(layout.chunks * chunkSize)..setAll(0, data);
    final crc = crc32(data);
    return QrPaperBackup._(layout, (id ?? crc) & 0xFFFFFFFF, crc, padded);
  }

  new _(this.layout, this.id, this.fileCrc, this._padded);

  final Uint8List _padded;

  /// How the file is spread over pages.
  final QrBackupLayout layout;

  /// The backup's id.
  final int id;

  /// CRC-32 of the file.
  final int fileCrc;

  /// Pages to print, data and parity.
  int get pages => layout.pages;

  Uint8List _chunk(int c) {
    final size = layout.chunkSize;
    return c < 0
        ? Uint8List(size)
        : Uint8List.sublistView(_padded, c * size, (c + 1) * size);
  }

  /// The code in [slot] of [page], both from 0.
  QrBackupCode code(int page, int slot) {
    if (page < 0 || page >= pages || slot < 0 || slot >= layout.codesOn(page)) {
      throw RangeError('No code $slot on page $page.');
    }
    final g = layout.groupOf(page);
    final w = layout.placeOf(page);
    final k = layout.dataIn(g);
    final payload = w < k
        ? Uint8List.fromList(_chunk(layout.chunkOf(g, w, slot)))
        : parityChunk(
            [for (var c = 0; c < k; c++) _chunk(layout.chunkOf(g, c, slot))],
            w - k,
            layout.parityPages,
          );
    return QrBackupCode(
      id: id,
      page: page,
      slot: slot,
      layout: layout,
      fileCrc: fileCrc,
      payload: payload,
    );
  }

  /// Every code on [page], in slot order.
  List<QrBackupCode> codesOn(int page) => [
    for (var s = 0; s < layout.codesOn(page); s++) code(page, s),
  ];

  /// The code in [slot] of [page] as a binary QR code at [ecc]; every
  /// code of a backup has the same version.
  QrCode qrCode(int page, int slot, {EccLevel ecc = EccLevel.medium}) =>
      QrEncoder(options: EncodeOptions(ecc: ecc, boostEcc: false))
          .encodeBytes(code(page, slot).toBytes());
}
