import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';

final RegExp _number = RegExp(r'^\+?[0-9*#().\- ]{1,32}$');

/// Reads `sms:number?body=text` (RFC 5724) and `SMSTO:number:text`.
final class SmsParser implements ContentParser {
  /// Creates the parser.
  const factory() = SmsParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final trimmed = text.trim();
    final rfc = afterPrefix(trimmed, 'sms:');
    final legacy = afterPrefix(trimmed, 'SMSTO:');
    if (rfc == null && legacy == null) {
      return null;
    }
    final (String number, String? body) = rfc != null
        ? _rfc(rfc)
        : _legacy(legacy!);
    if (!_number.hasMatch(number) || (body?.length ?? 0) > 1600) {
      return MalformedContent('sms', MalformedReason.invalidField, text);
    }
    return SmsContent(number, body: body);
  }

  (String, String?) _rfc(String rest) {
    final query = rest.indexOf('?');
    final number = Uri.decodeComponent(
      (query < 0 ? rest : rest.substring(0, query)).split(',').first,
    );
    final params = query < 0
        ? const <String, String>{}
        : Uri.splitQueryString(rest.substring(query + 1));
    return (number, params['body']);
  }

  (String, String?) _legacy(String rest) {
    final colon = rest.indexOf(':');
    return colon < 0
        ? (rest, null)
        : (rest.substring(0, colon), rest.substring(colon + 1));
  }
}
