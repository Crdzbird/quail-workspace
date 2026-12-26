import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/payments/upi_payment_content.dart';

/// Reads UPI payment requests, `upi://pay?pa=...` (ADR 0049).
final class UpiParser implements ContentParser {
  /// Creates the parser.
  const factory() = UpiParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final rest = afterPrefix(text.trim(), 'upi://pay');
    if (rest == null || !(rest.isEmpty || rest.startsWith('?'))) {
      return null;
    }
    final q = Uri.splitQueryString(rest.isEmpty ? '' : rest.substring(1));
    final payee = q['pa'];
    if (payee == null || !payee.contains('@')) {
      return MalformedContent('upi', MalformedReason.missingField, text);
    }
    return UpiPaymentContent(
      payee,
      name: q['pn'],
      amount: q['am'],
      currency: q['cu'] ?? 'INR',
      note: q['tn'],
      reference: q['tr'],
      merchantCode: q['mc'],
    );
  }
}
