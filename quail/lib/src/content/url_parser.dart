import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';

/// Largest URL accepted (ADR 0012).
const int maxUrlLength = 4096;

/// Reads `http` and `https` links (RFC 3986).
final class UrlParser implements ContentParser {
  /// Creates the parser.
  const factory() = UrlParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = text.trim();
    if (afterPrefix(body, 'http://') == null &&
        afterPrefix(body, 'https://') == null) {
      return null;
    }
    if (body.length > maxUrlLength) {
      return MalformedContent('url', MalformedReason.tooLarge, text);
    }
    final uri = Uri.tryParse(body);
    if (uri == null ||
        uri.host.isEmpty ||
        hasControl(body) ||
        body.contains(' ')) {
      return MalformedContent('url', MalformedReason.invalidField, text);
    }
    return UrlContent(uri, raw: body);
  }
}
