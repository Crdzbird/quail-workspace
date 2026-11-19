part of 'qr_content.dart';

/// A web link (RFC 3986), `http` or `https`.
final class UrlContent extends QrContent {
  /// Creates a link.
  const factory(Uri uri, {String? raw}) = UrlContent._;

  const new _(this.uri, {this.raw});

  /// The link.
  final Uri uri;

  /// The link exactly as scanned (before normalisation), if parsed.
  final String? raw;

  @override
  String toPayload() => raw ?? uri.toString();
}
