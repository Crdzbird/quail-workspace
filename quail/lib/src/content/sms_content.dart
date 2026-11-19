part of 'qr_content.dart';

/// A text message (`sms:` of RFC 5724; `SMSTO:` is also read).
final class SmsContent extends QrContent {
  /// Creates a message to [number].
  const factory(String number, {String? body}) = SmsContent._;

  const new _(this.number, {this.body});

  /// The recipient.
  final String number;

  /// The message, if any.
  final String? body;

  @override
  String toPayload() => 'sms:$number${_query({'body': body})}';
}
