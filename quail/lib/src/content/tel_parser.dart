import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';

final RegExp _number = RegExp(r'^\+?[0-9*#().\- ]{1,32}$');

/// Reads `tel:` numbers (RFC 3966; parameters after `;` are ignored).
final class TelParser implements ContentParser {
  /// Creates the parser.
  const factory() = TelParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = afterPrefix(text.trim(), 'tel:');
    if (body == null) {
      return null;
    }
    final number = Uri.decodeComponent(body.split(';').first);
    if (!_number.hasMatch(number) || !number.contains(RegExp('[0-9]'))) {
      return MalformedContent('tel', MalformedReason.invalidField, text);
    }
    return PhoneContent(number);
  }
}
