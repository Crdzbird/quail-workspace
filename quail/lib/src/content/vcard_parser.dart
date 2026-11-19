import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/content/vcard_lines.dart';

/// Reads `BEGIN:VCARD ... END:VCARD` (RFC 6350; RFC 2426 cards also read).
final class VCardParser implements ContentParser {
  /// Creates the parser.
  const factory() = VCardParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = text.trim();
    if (afterPrefix(body, 'BEGIN:VCARD') == null) {
      return null;
    }
    MalformedContent bad(MalformedReason r) =>
        MalformedContent('vcard', r, text);
    if (!body.toUpperCase().endsWith('END:VCARD')) {
      return bad(MalformedReason.missingField);
    }
    final lines = cardLines(body);
    if (lines == null) {
      return bad(MalformedReason.tooLarge);
    }
    List<String> all(String key) => [
      for (final (k, v) in lines)
        if (k == key) v,
    ];
    String? one(String key) => all(key).firstOrNull;
    final structured = one('N')?.split(';');
    final name =
        one('FN') ??
        [
          ?structured?.elementAtOrNull(1),
          ?structured?.elementAtOrNull(0),
        ].join(' ').trim();
    if (name.isEmpty) {
      return bad(MalformedReason.missingField);
    }
    return ContactContent(
      name,
      phones: all('TEL'),
      emails: all('EMAIL'),
      organization: one('ORG'),
      url: one('URL'),
      address: one('ADR')?.split(';').where((p) => p.isNotEmpty).join(', '),
      note: one('NOTE'),
    );
  }
}
