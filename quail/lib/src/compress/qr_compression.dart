import 'package:meta/meta.dart';
import 'package:quail/src/compress/qr_dictionary.dart';
import 'package:quail/src/reference/qr_code.dart';

/// A payload, its compressed form and both codes (ADR 0068).
@immutable
final class QrCompression {
  /// Creates a result.
  const factory({
    required String original,
    required String payload,
    required QrDictionary dictionary,
    required QrCode before,
    required QrCode after,
  }) = QrCompression._;

  const new _({
    required this.original,
    required this.payload,
    required this.dictionary,
    required this.before,
    required this.after,
  });

  /// The text as given.
  final String original;

  /// The fallback link with the compressed data, to encode.
  final String payload;

  /// The dictionary that compressed it best.
  final QrDictionary dictionary;

  /// The code of [original].
  final QrCode before;

  /// The code of [payload].
  final QrCode after;

  /// Whether the compressed code needs a smaller version.
  bool get smaller => after.version < before.version;
}
