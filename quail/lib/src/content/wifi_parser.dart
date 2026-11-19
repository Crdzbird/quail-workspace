import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/field_codec.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/content/wifi_security.dart';

/// Reads `WIFI:T:WPA;S:name;P:secret;H:true;;` (ZXing convention).
final class WifiParser implements ContentParser {
  /// Creates the parser.
  const factory() = WifiParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = afterPrefix(text.trim(), 'WIFI:');
    if (body == null) {
      return null;
    }
    MalformedContent bad(MalformedReason r) =>
        MalformedContent('wifi', r, text);
    final fields = splitFields(body);
    if (fields == null) {
      return bad(MalformedReason.badEncoding);
    }
    final ssid = fields['S']?.first ?? '';
    final password = fields['P']?.first;
    if (ssid.isEmpty || ssid.length > 32 || (password?.length ?? 0) > 64) {
      return bad(
        ssid.isEmpty
            ? MalformedReason.missingField
            : MalformedReason.invalidField,
      );
    }
    final code = (fields['T']?.first ?? '').toUpperCase();
    final security = code.isEmpty
        ? (password == null ? WifiSecurity.none : WifiSecurity.wpa)
        : WifiSecurity.values
              .where(
                (s) =>
                    s.code.toUpperCase() == code ||
                    (code == 'WPA2' && s == WifiSecurity.wpa),
              )
              .firstOrNull;
    if (security == null) {
      return bad(MalformedReason.invalidField);
    }
    return WifiContent(
      ssid,
      security: security,
      password: security == WifiSecurity.none ? null : password,
      hidden: (fields['H']?.first ?? '').toLowerCase() == 'true',
    );
  }
}
