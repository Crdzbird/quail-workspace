import 'dart:typed_data';

import 'package:quail/src/backup/qr_backup_code.dart';
import 'package:quail/src/backup/qr_backup_layout.dart';
import 'package:quail/src/stream/crc32.dart';

/// Bytes in a backup code's header (ADR 0082).
const int backupHeaderBytes = 28;

const int _marker = 0xBA;
const int _version = 1;

int _crcOf(List<int> head, List<int> payload) =>
    crc32([...head.take(backupHeaderBytes - 4), ...payload]);

/// [code] as bytes: the header, then the payload.
Uint8List backupCodeBytes(QrBackupCode code) {
  final l = code.layout;
  final d = ByteData(backupHeaderBytes)
    ..setUint8(0, _marker)
    ..setUint8(1, _version)
    ..setUint32(2, code.id)
    ..setUint16(6, code.page)
    ..setUint8(8, code.slot)
    ..setUint16(9, l.pages)
    ..setUint8(11, l.perPage)
    ..setUint8(12, l.groupPages)
    ..setUint8(13, l.parityPages)
    ..setUint16(14, l.chunkSize)
    ..setUint32(16, l.length)
    ..setUint32(20, code.fileCrc);
  final head = d.buffer.asUint8List();
  d.setUint32(24, _crcOf(head, code.payload));
  return Uint8List.fromList([...head, ...code.payload]);
}

/// The backup code in [bytes], or null when they are not one, their CRC
/// does not match or the header is inconsistent.
QrBackupCode? parseBackupCode(List<int> bytes) {
  if (bytes.length <= backupHeaderBytes ||
      bytes[0] != _marker ||
      bytes[1] != _version) {
    return null;
  }
  final all = Uint8List.fromList(bytes);
  final d = ByteData.sublistView(all);
  final payload = Uint8List.sublistView(all, backupHeaderBytes);
  if (d.getUint32(24) != _crcOf(all, payload)) {
    return null;
  }
  final layout = QrBackupLayout(
    length: d.getUint32(16),
    chunkSize: d.getUint16(14),
    perPage: d.getUint8(11),
    groupPages: d.getUint8(12),
    parityPages: d.getUint8(13),
  );
  final page = d.getUint16(6);
  final slot = d.getUint8(8);
  final ok =
      layout.valid &&
      layout.pages == d.getUint16(9) &&
      page < layout.pages &&
      slot < layout.codesOn(page) &&
      payload.length == layout.chunkSize;
  return ok
      ? QrBackupCode(
          id: d.getUint32(2),
          page: page,
          slot: slot,
          layout: layout,
          fileCrc: d.getUint32(20),
          payload: Uint8List.fromList(payload),
        )
      : null;
}
