import 'package:quail/src/compress/compressed_payload.dart';
import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/content_registry.dart';
import 'package:quail/src/content/qr_content.dart';

/// Reads compressed payloads (ADR 0068): the expanded text is parsed by
/// the standard registry, so a compressed contact reads as a
/// `ContactContent` like any other. Payloads that do not expand, or that
/// expand into another compressed payload, are left to the other parsers,
/// which see the fallback link.
final class CompressedParser implements ContentParser {
  /// Creates the parser.
  const factory() = CompressedParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final expanded = expandPayload(text);
    if (expanded == null || expandPayload(expanded) != null) {
      return null;
    }
    return ContentRegistry.standard().parse(expanded);
  }
}
