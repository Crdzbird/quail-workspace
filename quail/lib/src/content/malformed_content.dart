part of 'qr_content.dart';

/// Content that looked like a known format but broke its rules. The raw
/// text is kept; nothing in it should be acted on.
final class MalformedContent extends QrContent {
  /// Creates a rejection of [format] for [reason].
  const factory(String format, MalformedReason reason, String raw) =
      MalformedContent._;

  const new _(this.format, this.reason, this.raw);

  /// The format it resembled, for example `wifi`.
  final String format;

  /// Why it was rejected.
  final MalformedReason reason;

  /// The payload as scanned.
  final String raw;

  @override
  String toPayload() => raw;
}
