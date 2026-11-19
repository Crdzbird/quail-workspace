import 'package:quail/src/content/contact_format.dart';
import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/field_codec.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';

/// Reads `MECARD:N:Last,First;TEL:...;EMAIL:...;;` (NTT Docomo MeCard).
final class MeCardParser implements ContentParser {
  /// Creates the parser.
  const factory() = MeCardParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = afterPrefix(text.trim(), 'MECARD:');
    if (body == null) {
      return null;
    }
    final fields = splitFields(body);
    if (fields == null) {
      return MalformedContent('mecard', MalformedReason.badEncoding, text);
    }
    final raw = fields['N']?.first ?? '';
    if (raw.isEmpty) {
      return MalformedContent('mecard', MalformedReason.missingField, text);
    }
    final parts = raw.split(',');
    final name = parts.length == 2 ? '${parts[1]} ${parts[0]}'.trim() : raw;
    return ContactContent(
      name,
      phones: fields['TEL'] ?? const [],
      emails: fields['EMAIL'] ?? const [],
      organization: fields['ORG']?.first,
      url: fields['URL']?.first,
      address: fields['ADR']?.first,
      note: fields['NOTE']?.first,
      format: ContactFormat.mecard,
    );
  }
}
