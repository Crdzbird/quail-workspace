import 'dart:convert';
import 'dart:typed_data';

import 'package:quail/src/reader/qr_content_type.dart';

/// The text of a read symbol under ADR 0012: an ECI decides when present;
/// otherwise the bytes must be valid UTF-8, and the decoder's own
/// character set guess is used only when [charsetFallback] allows it.
({String? text, bool valid, bool guessed}) resultText({
  required Uint8List raw,
  required Uint8List decoderText,
  required bool hasEci,
  required QrContentType contentType,
  required bool charsetFallback,
}) {
  if (hasEci) {
    final valid = contentType != QrContentType.unknownEci;
    return (
      text: valid ? utf8.decode(decoderText, allowMalformed: true) : null,
      valid: valid,
      guessed: false,
    );
  }
  try {
    return (text: utf8.decode(raw), valid: true, guessed: false);
  } on FormatException {
    if (!charsetFallback) {
      return (text: null, valid: false, guessed: false);
    }
    return (
      text: utf8.decode(decoderText, allowMalformed: true),
      valid: true,
      guessed: true,
    );
  }
}
