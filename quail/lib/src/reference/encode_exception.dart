import 'package:quail/src/reference/encode_error_code.dart';

/// Thrown when an input cannot be encoded, by `QrEncoder` and by the
/// reference encoder.
final class EncodeException implements Exception {
  /// Creates an exception. The bit counts are set for
  /// [EncodeErrorCode.capacityExceeded].
  const factory(EncodeErrorCode code, {int requiredBits, int capacityBits}) =
      EncodeException._;

  const new _(this.code, {this.requiredBits = 0, this.capacityBits = 0});

  /// The reason.
  final EncodeErrorCode code;

  /// Bits the payload needs at the largest allowed version, or -1 when a
  /// character count overflows its indicator there.
  final int requiredBits;

  /// Data bits available at the largest allowed version and requested level.
  final int capacityBits;

  @override
  String toString() =>
      'EncodeException(${code.name}, required: $requiredBits, '
      'capacity: $capacityBits)';
}
