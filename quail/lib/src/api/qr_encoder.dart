import 'dart:convert';

import 'package:quail/src/core/quail.dart';
import 'package:quail/src/core/quail_backend.dart';
import 'package:quail/src/core/run_off.dart';
import 'package:quail/src/native/native_encode.dart';
import 'package:quail/src/reference/encode_error_code.dart';
import 'package:quail/src/reference/encode_exception.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/reference/reference_encoder.dart' as reference;

/// Encodes text and bytes into a [QrCode] with the C++ core (R1), or with
/// the pure-Dart reference encoder on the web when the core's module could
/// not load (ADR 0004, ADR 0023); CI proves both give identical matrices.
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
    if (text.runes.any((r) => r >= 0xD800 && r <= 0xDFFF)) {
      throw const EncodeException(EncodeErrorCode.invalidUtf8);
    }
    if (_fallback) {
      return reference.encodeUtf8(utf8.encode(text), options);
    }
    return nativeEncode(utf8.encode(text), options);
  }

  /// Encodes [data] as one byte segment without ECI.
  QrCode encodeBytes(List<int> data) {
    if (_fallback) {
      return reference.encodeBinary(data, options);
    }
    return nativeEncode(data, options, binary: true);
  }

  static bool get _fallback => Quail.backend == QuailBackend.dartFallback;

  /// Encodes [text] on a short-lived isolate (use for large payloads).
  Future<QrCode> encodeInBackground(String text) => runOff(() => encode(text));
}
