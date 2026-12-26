import 'package:meta/meta.dart';
import 'package:quail_trust/src/qr_trust_status.dart';

/// The outcome of `QrTrust.verify` (ADR 0054).
@immutable
final class QrTrustResult {
  /// Creates a result.
  const factory(
    QrTrustStatus status, {
    required String payload,
    String? signer,
    String? keyId,
  }) = QrTrustResult._;

  const new _(this.status, {required this.payload, this.signer, this.keyId});

  /// The verdict.
  final QrTrustStatus status;

  /// The payload without its signature, to act on.
  final String payload;

  /// Name of the trusted signer, when [status] is verified or forged.
  final String? signer;

  /// The key id the code claims, when signed.
  final String? keyId;
}
