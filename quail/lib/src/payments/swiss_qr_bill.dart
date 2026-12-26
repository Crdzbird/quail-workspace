import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/payments/swiss_address.dart';

const List<String> _none = ['', '', '', '', '', '', ''];

/// A Swiss QR-bill payment part (version 2.0, ADR 0049). Print it with
/// error correction M and the Swiss cross in the middle
/// (`QuailLogo.swissCross` in quail_flutter).
final class SwissQrBill extends QrContent {
  /// Creates a bill paying [creditor] at [iban] in [currency] (`CHF` or
  /// `EUR`); [referenceType] is `QRR`, `SCOR` or `NON`.
  const factory({
    required String iban,
    required SwissAddress creditor,
    String currency,
    String? amount,
    SwissAddress? debtor,
    String referenceType,
    String? reference,
    String? message,
    String? billing,
  }) = SwissQrBill._;

  const new _({
    required this.iban,
    required this.creditor,
    this.currency = 'CHF',
    this.amount,
    this.debtor,
    this.referenceType = 'NON',
    this.reference,
    this.message,
    this.billing,
  });

  /// IBAN or QR-IBAN of the creditor, `CH` or `LI`.
  final String iban;

  /// Who is paid.
  final SwissAddress creditor;

  /// `CHF` or `EUR`.
  final String currency;

  /// Amount such as `1949.75`, or null for the payer to fill in.
  final String? amount;

  /// Who pays, or null.
  final SwissAddress? debtor;

  /// `QRR` (QR reference), `SCOR` (creditor reference) or `NON`.
  final String referenceType;

  /// The reference for [referenceType].
  final String? reference;

  /// Unstructured message to the payer.
  final String? message;

  /// Structured billing information (`//S1/...`).
  final String? billing;

  @override
  String toPayload() => [
    'SPC',
    '0200',
    '1',
    iban.replaceAll(' ', ''),
    ...creditor.lines(),
    ..._none,
    amount ?? '',
    currency,
    ...?debtor?.lines(),
    if (debtor == null) ..._none,
    referenceType,
    reference?.replaceAll(' ', '') ?? '',
    message ?? '',
    'EPD',
    ?billing,
  ].join('\n');
}
