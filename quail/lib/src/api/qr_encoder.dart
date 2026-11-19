import 'dart:convert';
import 'dart:isolate';

import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';

/// Encodes text and bytes into a [QrCode] with the C++ core (R1).
final class QrEncoder {
  /// Creates an encoder with [options].
  const factory({EncodeOptions options}) = QrEncoder._;

  const new _({this.options = const EncodeOptions()});

  /// Encoding options: level, version range, mask, boost and ECI.
  final EncodeOptions options;

  /// Encodes [text] as UTF-8 with optimal segmentation.
  ///
  /// Throws an [EncodeException]: `invalidUtf8` for unpaired surrogates,
  /// `emptyPayload` for an empty string, `capacityExceeded` when it does not
  /// fit, `invalidArgument` for out-of-range options.
  QrCode encode(String text) {
    ensureAbi();
    if (text.runes.any((r) => r >= 0xD800 && r <= 0xDFFF)) {
      throw const EncodeException(EncodeErrorCode.invalidUtf8);
    }
    return nativeEncode(utf8.encode(text), options);
  }

  /// Encodes [data] as one byte segment without ECI.
  QrCode encodeBytes(List<int> data) {
    ensureAbi();
    return nativeEncode(data, options, binary: true);
  }

  /// Encodes [text] on a short-lived isolate (use for large payloads).
  Future<QrCode> encodeInIsolate(String text) =>
      Isolate.run(() => encode(text));
}
