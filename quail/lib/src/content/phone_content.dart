part of 'qr_content.dart';

/// A telephone number (`tel:`, RFC 3966).
final class PhoneContent extends QrContent {
  /// Creates a phone number.
  const factory(String number) = PhoneContent._;

  const new _(this.number);

  /// The number, for example `+4930123456`.
  final String number;

  @override
  String toPayload() => 'tel:$number';
}
