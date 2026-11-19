import 'package:quail/src/content/qr_content.dart';

/// Reads one payload format (R20). Implementations never throw: they
/// return null for other formats and `MalformedContent` for broken input.
abstract interface class ContentParser {
  /// The content of [text], or null when it is not this parser's format.
  QrContent? parse(String text);
}
