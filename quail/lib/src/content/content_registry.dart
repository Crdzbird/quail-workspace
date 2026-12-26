import 'package:quail/src/compress/compressed_parser.dart';
import 'package:quail/src/content/calendar_parser.dart';
import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/crypto_parser.dart';
import 'package:quail/src/content/deep_link_parser.dart';
import 'package:quail/src/content/epc_parser.dart';
import 'package:quail/src/content/geo_parser.dart';
import 'package:quail/src/content/mailto_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/mecard_parser.dart';
import 'package:quail/src/content/otp_auth_parser.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/content/sms_parser.dart';
import 'package:quail/src/content/tel_parser.dart';
import 'package:quail/src/content/url_parser.dart';
import 'package:quail/src/content/vcard_parser.dart';
import 'package:quail/src/content/wifi_parser.dart';
import 'package:quail/src/matter/matter_parser.dart';
import 'package:quail/src/payments/emv_parser.dart';
import 'package:quail/src/payments/swiss_parser.dart';
import 'package:quail/src/payments/upi_parser.dart';

/// Largest payload parsed: the capacity of a version 40-L numeric symbol.
const int maxPayloadLength = 7089;

/// Runs content parsers by priority (R20, ADR 0012). Apps register their
/// own parsers; unknown content becomes [TextContent].
final class ContentRegistry {
  /// An empty registry.
  factory() = ContentRegistry._;

  new _();

  /// A registry with every built-in parser.
  factory standard() => ContentRegistry()
    ..register(const CompressedParser(), name: 'compressed', priority: 200)
    ..register(const WifiParser(), name: 'wifi', priority: 100)
    ..register(const MeCardParser(), name: 'mecard', priority: 100)
    ..register(const VCardParser(), name: 'vcard', priority: 100)
    ..register(const CalendarParser(), name: 'calendar', priority: 90)
    ..register(const EpcParser(), name: 'epc', priority: 100)
    ..register(const OtpAuthParser(), name: 'otpauth', priority: 100)
    ..register(const GeoParser(), name: 'geo', priority: 100)
    ..register(const TelParser(), name: 'tel', priority: 100)
    ..register(const SmsParser(), name: 'sms', priority: 100)
    ..register(const MailtoParser(), name: 'mailto', priority: 100)
    ..register(const CryptoParser(), name: 'crypto', priority: 100)
    ..register(const EmvParser(), name: 'emv', priority: 100)
    ..register(const UpiParser(), name: 'upi', priority: 100)
    ..register(const SwissQrBillParser(), name: 'swiss', priority: 100)
    ..register(const MatterParser(), name: 'matter', priority: 100)
    ..register(const UrlParser(), name: 'url', priority: 50)
    ..register(const DeepLinkParser(), name: 'deeplink', priority: 10);

  final List<({ContentParser parser, String name, int priority})> _parsers = [];

  /// Adds [parser]; higher [priority] runs first, ties in order added.
  void register(
    ContentParser parser, {
    required String name,
    int priority = 0,
  }) {
    final at = _parsers.indexWhere((p) => p.priority < priority);
    final entry = (parser: parser, name: name, priority: priority);
    _parsers.insert(at < 0 ? _parsers.length : at, entry);
  }

  /// The content of [text]. Never throws: a parser that fails yields
  /// [MalformedContent] with [MalformedReason.badEncoding].
  QrContent parse(String text) {
    if (text.length > maxPayloadLength) {
      return MalformedContent('text', MalformedReason.tooLarge, text);
    }
    for (final entry in _parsers) {
      try {
        final content = entry.parser.parse(text);
        if (content != null) {
          return content;
        }
      } on Object {
        return MalformedContent(entry.name, MalformedReason.badEncoding, text);
      }
    }
    return TextContent(text);
  }
}
