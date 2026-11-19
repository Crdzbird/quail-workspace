import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/qr_content.dart';

/// Payment URI schemes read as [CryptoPaymentContent].
const Set<String> cryptoSchemes = {
  'bitcoin',
  'bitcoincash',
  'litecoin',
  'dogecoin',
  'ethereum',
  'monero',
};

final RegExp _uri = RegExp(r'^([a-zA-Z]+):([^?\s]+)(?:\?(\S*))?$');

/// Reads `bitcoin:address?amount=..&label=..&message=..` (BIP 21) and the
/// same shape for the other [cryptoSchemes] (EIP-681 for `ethereum`).
final class CryptoParser implements ContentParser {
  /// Creates the parser.
  const factory() = CryptoParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final m = _uri.firstMatch(text.trim());
    final scheme = m?[1]?.toLowerCase();
    if (m == null || !cryptoSchemes.contains(scheme)) {
      return null;
    }
    final address = m[2]!.replaceFirst(RegExp('^//'), '');
    final params = m[3] == null
        ? const <String, String>{}
        : Uri.splitQueryString(m[3]!);
    final amount = params['amount'] ?? params['value'];
    final valid =
        RegExp(r'^[a-zA-Z0-9@/.\-]{8,128}$').hasMatch(address) &&
        (amount == null || RegExp(r'^\d+(\.\d+)?([eE]\d+)?$').hasMatch(amount));
    if (!valid) {
      return MalformedContent(scheme!, MalformedReason.invalidField, text);
    }
    return CryptoPaymentContent(
      scheme!,
      address,
      amount: amount,
      label: params['label'],
      message: params['message'],
    );
  }
}
