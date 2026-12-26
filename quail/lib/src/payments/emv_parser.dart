import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/payments/crc16.dart';
import 'package:quail/src/payments/emv_merchant_content.dart';
import 'package:quail/src/payments/emv_tlv.dart';

/// Reads EMVCo merchant presented codes (ADR 0049): they start with
/// payload format `000201` and end with a CRC-16 that must match.
final class EmvParser implements ContentParser {
  /// Creates the parser.
  const factory() = EmvParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    if (!text.startsWith('000201')) {
      return null;
    }
    final fields = readTlv(text);
    final crc = text.length >= 4 ? text.substring(text.length - 4) : '';
    final body = text.substring(0, text.length - crc.length);
    if (fields == null ||
        fields.last.$1 != 63 ||
        !body.endsWith('6304') ||
        emvCrc(body) != crc.toUpperCase()) {
      return MalformedContent('emv', MalformedReason.invalidField, text);
    }
    return EmvMerchantContent(fields.sublist(0, fields.length - 1));
  }
}
