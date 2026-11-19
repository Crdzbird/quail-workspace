import 'dart:typed_data';

import 'package:quail/src/reader/qr_point.dart';
import 'package:quail/src/reader/qr_read_error.dart';
import 'package:quail/src/reader/qr_symbol_info.dart';

/// One symbol read from a frame (R13).
final class QrReadResult {
  /// Creates a result.
  const factory({
    required String? text,
    required bool textValid,
    required bool charsetGuessed,
    required Uint8List rawBytes,
    required Uint8List eciBytes,
    required bool hasEci,
    required QrSymbolInfo info,
    required List<QrPoint> corners,
    required QrReadError error,
    required String errorMessage,
    required int frameId,
    Duration? timestamp,
  }) = QrReadResult._;

  const new _({
    required this.text,
    required this.textValid,
    required this.charsetGuessed,
    required this.rawBytes,
    required this.eciBytes,
    required this.hasEci,
    required this.info,
    required this.corners,
    required this.error,
    required this.errorMessage,
    required this.frameId,
    this.timestamp,
  });

  /// The payload as text, or null when it is not valid text in its
  /// declared or default (UTF-8) character set (ADR 0012).
  final String? text;

  /// Whether [text] decoded without errors.
  final bool textValid;

  /// Whether [text] came from a character set guess the caller allowed.
  final bool charsetGuessed;

  /// The payload bytes exactly as stored, without ECI processing.
  final Uint8List rawBytes;

  /// The payload following the ECI protocol.
  final Uint8List eciBytes;

  /// Whether the symbol declared an ECI.
  final bool hasEci;

  /// Symbol metadata.
  final QrSymbolInfo info;

  /// Four corners in source pixels: top left, top right, bottom right,
  /// bottom left of the symbol as read.
  final List<QrPoint> corners;

  /// Why the symbol was not decoded, or [QrReadError.none].
  final QrReadError error;

  /// The decoder's message for [error].
  final String errorMessage;

  /// The frame it came from.
  final int frameId;

  /// The frame's capture time, if the caller gave one.
  final Duration? timestamp;

  /// Whether the symbol decoded.
  bool get isValid => error == QrReadError.none;
}
