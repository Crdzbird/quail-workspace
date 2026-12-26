import 'package:quail/src/payments/emv_merchant_content.dart';
import 'package:quail/src/payments/emv_tlv.dart';

String _promptPayPhone(String phone) {
  final digits = phone.replaceAll(RegExp('[^0-9]'), '');
  final national = digits.startsWith('66') ? digits.substring(2) : digits;
  final local = national.startsWith('0') ? national.substring(1) : national;
  return '66$local'.padLeft(13, '0');
}

/// Builders for common EMV merchant codes (ADR 0049).
abstract final class EmvCodes {
  /// A static Pix code (Brazil) paying [key] (phone, email, CPF, CNPJ or
  /// random key) to [name] in [city], optionally for [amount] (such as
  /// `12.50`) with a transaction id [txid].
  static EmvMerchantContent pix({
    required String key,
    required String name,
    required String city,
    String? amount,
    String txid = '***',
    String? description,
  }) => EmvMerchantContent([
    (0, '01'),
    (
      26,
      writeTlv([
        (0, pixGui),
        (1, key),
        if (description != null) (2, description),
      ]),
    ),
    (52, '0000'),
    (53, '986'),
    if (amount != null) (54, amount),
    (58, 'BR'),
    (59, name),
    (60, city),
    (62, writeTlv([(5, txid)])),
  ]);

  /// A PromptPay code (Thailand) paying a mobile [phone] or a 13 digit
  /// [taxId], optionally for [amount] in baht.
  static EmvMerchantContent promptPay({
    String? phone,
    String? taxId,
    String? amount,
  }) {
    final target = switch ((phone, taxId)) {
      (final p?, _) => (1, _promptPayPhone(p)),
      (null, final t?) => (2, t.replaceAll(RegExp('[^0-9]'), '')),
      _ => throw ArgumentError('Give a phone or a tax id.'),
    };
    return EmvMerchantContent([
      (0, '01'),
      (1, amount == null ? '11' : '12'),
      (29, writeTlv([(0, promptPayAid), target])),
      (53, '764'),
      if (amount != null) (54, amount),
      (58, 'TH'),
    ]);
  }
}
