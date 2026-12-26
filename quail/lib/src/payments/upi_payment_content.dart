import 'package:quail/src/content/qr_content.dart';

/// A UPI payment request (India), `upi://pay?pa=...` (ADR 0049).
final class UpiPaymentContent extends QrContent {
  /// Creates a request to pay the UPI address [payee].
  const factory(
    String payee, {
    String? name,
    String? amount,
    String currency,
    String? note,
    String? reference,
    String? merchantCode,
  }) = UpiPaymentContent._;

  const new _(
    this.payee, {
    this.name,
    this.amount,
    this.currency = 'INR',
    this.note,
    this.reference,
    this.merchantCode,
  });

  /// UPI address (`pa`), such as `shop@bank`.
  final String payee;

  /// Payee name (`pn`).
  final String? name;

  /// Amount (`am`), such as `250.00`.
  final String? amount;

  /// Currency (`cu`), `INR`.
  final String currency;

  /// Transaction note (`tn`).
  final String? note;

  /// Transaction reference (`tr`).
  final String? reference;

  /// Merchant category code (`mc`).
  final String? merchantCode;

  @override
  String toPayload() {
    final params = {
      'pa': payee,
      'pn': name,
      'am': amount,
      'cu': currency,
      'tn': note,
      'tr': reference,
      'mc': merchantCode,
    };
    final query = [
      for (final MapEntry(:key, :value) in params.entries)
        if (value != null) '$key=${Uri.encodeComponent(value)}',
    ].join('&');
    return 'upi://pay?$query';
  }
}
