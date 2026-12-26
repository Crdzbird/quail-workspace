import 'package:quail/quail.dart';

/// Icons quail draws itself for the middle of a code (ADR 0040), so a code
/// can show what it holds without an image asset.
enum QrIcon {
  /// A link.
  link,

  /// A Wi-Fi network.
  wifi,

  /// A contact card.
  contact,

  /// An email address.
  mail,

  /// A phone number or text message.
  phone,

  /// A place on a map.
  location,

  /// A calendar event.
  calendar,

  /// A payment.
  payment,

  /// The Swiss cross a Swiss QR-bill must carry, black with a white cross
  /// and border (ADR 0049).
  swissCross;

  /// The icon for what [data] holds, or null for plain text and kinds
  /// without an icon.
  static QrIcon? forContent(String data) =>
      switch (ContentRegistry.standard().parse(data)) {
        UrlContent() || DeepLinkContent() => QrIcon.link,
        WifiContent() => QrIcon.wifi,
        ContactContent() => QrIcon.contact,
        EmailContent() => QrIcon.mail,
        PhoneContent() || SmsContent() => QrIcon.phone,
        GeoContent() => QrIcon.location,
        CalendarContent() => QrIcon.calendar,
        EpcPaymentContent() ||
        CryptoPaymentContent() ||
        EmvMerchantContent() ||
        UpiPaymentContent() => QrIcon.payment,
        SwissQrBill() => QrIcon.swissCross,
        _ => null,
      };
}
