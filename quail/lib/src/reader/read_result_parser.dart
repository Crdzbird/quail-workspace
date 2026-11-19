import 'dart:convert';

import 'package:quail/src/reader/byte_cursor.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/qr_content_type.dart';
import 'package:quail/src/reader/qr_format.dart';
import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/reader/qr_read_error.dart';
import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/qr_structured_append.dart';
import 'package:quail/src/reader/qr_symbol_info.dart';
import 'package:quail/src/reader/result_text.dart';
import 'package:quail/src/reference/ecc_level.dart';

T? _pick<T>(List<T> values, int index) =>
    index >= 0 && index < values.length ? values[index] : null;

String _string(ByteCursor c) =>
    utf8.decode(c.bytesField(), allowMalformed: true);

/// Reads one symbol of a `qr_read` result at [c] for [frame].
QrReadResult readOneResult(
  ByteCursor c,
  FrameView frame, {
  required bool charsetFallback,
}) {
  final error = _pick(QrReadError.values, c.i32()) ?? QrReadError.format;
  final version = c.i32();
  final ecc = _pick(EccLevel.values, c.i32());
  final mask = c.i32();
  final uec = c.i32();
  final orientation = c.i32();
  final flags = c.u32();
  final type = _pick(QrContentType.values, c.i32()) ?? QrContentType.binary;
  final sequenceSize = c.i32();
  final sequenceIndex = c.i32();
  final corners = [for (var i = 0; i < 4; i++) QrPoint(c.i32(), c.i32())];
  final name = _string(c);
  final symbology = _string(c);
  final sequenceId = _string(c);
  final decoderText = c.bytesField();
  final raw = c.bytesField();
  final eci = c.bytesField();
  final message = _string(c);
  final hasEci = flags & 4 != 0;
  final text = resultText(
    raw: raw,
    decoderText: decoderText,
    hasEci: hasEci,
    contentType: type,
    charsetFallback: charsetFallback,
  );
  return QrReadResult(
    text: text.text,
    textValid: text.valid,
    charsetGuessed: text.guessed,
    rawBytes: raw,
    eciBytes: eci,
    hasEci: hasEci,
    info: QrSymbolInfo(
      formatName: name,
      format: QrFormat.values.where((f) => f.label == name).firstOrNull,
      symbologyId: symbology,
      version: version > 0 ? version : null,
      ecc: ecc,
      mask: mask >= 0 && mask < 8 ? mask : null,
      unusedEcc: uec >= 0 ? uec / 1000 : null,
      orientation: orientation,
      mirrored: flags & 1 != 0,
      inverted: flags & 2 != 0,
      readerInit: flags & 8 != 0,
      contentType: type,
      secondChance: flags & 16 != 0,
      structuredAppend: sequenceSize > 0 && sequenceIndex >= 0
          ? QrStructuredAppend(
              index: sequenceIndex,
              count: sequenceSize,
              id: sequenceId,
            )
          : null,
    ),
    corners: corners,
    error: error,
    errorMessage: message,
    frameId: frame.frameId,
    timestamp: frame.timestamp,
  );
}
