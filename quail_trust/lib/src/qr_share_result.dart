import 'package:meta/meta.dart';
import 'package:quail_trust/src/qr_share_status.dart';

/// The outcome of `combineShares` (ADR 0084).
@immutable
final class QrShareResult {
  /// Creates a result.
  const factory(
    QrShareStatus status, {
    String? payload,
    int shares,
    int threshold,
  }) = QrShareResult._;

  const new _(this.status, {this.payload, this.shares = 0, this.threshold = 0});

  /// The verdict.
  final QrShareStatus status;

  /// The restored payload, when [status] is restored.
  final String? payload;

  /// Distinct valid shares of the split that was combined.
  final int shares;

  /// Shares that split needs, or 0 when no valid share was given.
  final int threshold;
}
