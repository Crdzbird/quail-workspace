import 'dart:typed_data';

import 'package:quail/src/reader/byte_cursor.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/read_result_parser.dart';

const int _magic = 0x31525251;

/// Parses a `qr_read` result buffer (format in docs/c-abi.md). Throws a
/// [FormatException] for a malformed buffer.
List<QrReadResult> parseReadResults(
  Uint8List bytes,
  FrameView frame, {
  bool charsetFallback = false,
}) {
  final c = ByteCursor(bytes);
  final count = c.u32() == _magic ? c.u32() : -1;
  if (count < 0 || count > 16) {
    throw const FormatException('Not a qr_read result.');
  }
  final out = [
    for (var i = 0; i < count; i++)
      readOneResult(c, frame, charsetFallback: charsetFallback),
  ];
  if (!c.done) {
    throw const FormatException('Trailing bytes in qr_read result.');
  }
  return out;
}
