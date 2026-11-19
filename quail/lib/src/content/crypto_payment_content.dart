part of 'qr_content.dart';

/// A cryptocurrency payment request (`bitcoin:` of BIP 21, `ethereum:` of
/// EIP-681 and similar `scheme:address?amount=` URIs).
final class CryptoPaymentContent extends QrContent {
  /// Creates a request to [address] on [scheme].
  const factory(
    String scheme,
    String address, {
    String? amount,
    String? label,
    String? message,
  }) = CryptoPaymentContent._;

  const new _(
    this.scheme,
    this.address, {
    this.amount,
    this.label,
    this.message,
  });

  /// Lower-case scheme, for example `bitcoin`.
  final String scheme;

  /// Destination address (for EIP-681 it may carry `@chainId`).
  final String address;

  /// Amount in the scheme's unit, as written, if any.
  final String? amount;

  /// Label, if any.
  final String? label;

  /// Message, if any.
  final String? message;

  @override
  String toPayload() =>
      '$scheme:$address'
      '${_query({'amount': amount, 'label': label, 'message': message})}';
}
