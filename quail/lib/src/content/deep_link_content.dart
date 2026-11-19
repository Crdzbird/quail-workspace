part of 'qr_content.dart';

/// A link with another scheme, for example an app deep link. Check it with
/// `ContentGuard` before opening it.
final class DeepLinkContent extends QrContent {
  /// Creates a deep link.
  const factory(Uri uri, {String? raw}) = DeepLinkContent._;

  const new _(this.uri, {this.raw});

  /// The link.
  final Uri uri;

  /// The link exactly as scanned (before normalisation), if parsed.
  final String? raw;

  @override
  String toPayload() => raw ?? uri.toString();
}
