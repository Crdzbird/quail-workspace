part of 'qr_content.dart';

/// Plain text, the fallback for anything unrecognised.
final class TextContent extends QrContent {
  /// Creates text content.
  const factory(String text) = TextContent._;

  const new _(this.text);

  /// The text.
  final String text;

  @override
  String toPayload() => text;
}
