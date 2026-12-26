import 'package:meta/meta.dart';
import 'package:quail_trust/src/qr_seal_status.dart';

/// The outcome of `QrRecipient.open` (ADR 0069).
@immutable
final class QrSealResult {
  /// Creates a result.
  const factory(QrSealStatus status, {String? payload}) = QrSealResult._;

  const new _(this.status, {this.payload});

  /// The verdict.
  final QrSealStatus status;

  /// The opened payload, when [status] is opened.
  final String? payload;
}
