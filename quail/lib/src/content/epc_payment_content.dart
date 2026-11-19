part of 'qr_content.dart';

/// A SEPA credit transfer (EPC QR code, EPC069-12 version 002). Account
/// fields are redacted in [toString] (ADR 0012).
final class EpcPaymentContent extends QrContent {
  /// Creates a transfer to [name] at [iban]; [amountCents] in euro cents.
  const factory({
    required String name,
    required String iban,
    String? bic,
    int? amountCents,
    String? purpose,
    String? reference,
    String? text,
  }) = EpcPaymentContent._;

  const new _({
    required this.name,
    required this.iban,
    this.bic,
    this.amountCents,
    this.purpose,
    this.reference,
    this.text,
  });

  /// Beneficiary name (at most 70 characters).
  final String name;

  /// Beneficiary IBAN.
  final String iban;

  /// Beneficiary BIC (optional in version 002).
  final String? bic;

  /// Amount in euro cents (1 to 99999999999), if any.
  final int? amountCents;

  /// Four-letter purpose code, if any.
  final String? purpose;

  /// Structured creditor reference (at most 35 characters), if any.
  final String? reference;

  /// Unstructured remittance text (at most 140 characters), if any.
  final String? text;

  /// The amount as `EUR12.34`, or empty.
  String get amountField {
    final cents = amountCents;
    if (cents == null) {
      return '';
    }
    return 'EUR${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
  }

  @override
  String toPayload() => [
    'BCD',
    '002',
    '1',
    'SCT',
    bic ?? '',
    name,
    iban,
    amountField,
    purpose ?? '',
    reference ?? '',
    text ?? '',
  ].join('\n');

  @override
  String toString() => 'EpcPaymentContent($name, iban: redacted, $amountField)';
}
