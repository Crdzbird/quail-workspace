import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/qr_content.dart';

final RegExp _scheme = RegExp(r'^([a-zA-Z][a-zA-Z0-9+.\-]{0,31}):');

/// Reads other URIs that look like links: `scheme://...` and Android
/// `intent:` URIs. Runs after the specific parsers.
final class DeepLinkParser implements ContentParser {
  /// Creates the parser.
  const factory() = DeepLinkParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = text.trim();
    final match = _scheme.firstMatch(body);
    if (match == null || body.contains(RegExp(r'\s'))) {
      return null;
    }
    final scheme = match[1]!.toLowerCase();
    final rest = body.substring(match.end);
    if (!rest.startsWith('//') && scheme != 'intent') {
      return null;
    }
    final uri = Uri.tryParse(body);
    return uri == null ? null : DeepLinkContent(uri, raw: body);
  }
}
