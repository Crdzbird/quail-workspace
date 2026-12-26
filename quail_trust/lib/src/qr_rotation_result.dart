import 'package:meta/meta.dart';
import 'package:quail_trust/src/qr_rotation_status.dart';

/// The outcome of `QrRotatingCode.verify` (ADR 0055).
@immutable
final class QrRotationResult {
  /// Creates a result.
  const factory(
    QrRotationStatus status, {
    required String payload,
    int? window,
  }) = QrRotationResult._;

  const new _(this.status, {required this.payload, this.window});

  /// The verdict.
  final QrRotationStatus status;

  /// The payload without its rotation tag.
  final String payload;

  /// The time window the code claims, when it has one.
  final int? window;
}
