import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/otp_type.dart';
import 'package:quail/src/content/prefix.dart';
import 'package:quail/src/content/qr_content.dart';

/// Reads `otpauth://totp/Issuer:account?secret=...&issuer=...` (Google
/// Authenticator key URI format).
final class OtpAuthParser implements ContentParser {
  /// Creates the parser.
  const factory() = OtpAuthParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final body = afterPrefix(text.trim(), 'otpauth://');
    if (body == null) {
      return null;
    }
    MalformedContent bad(MalformedReason r) =>
        MalformedContent('otpauth', r, text);
    final uri = Uri.tryParse('otpauth://$body');
    final type = OtpType.values
        .where((t) => t.name == uri?.host.toLowerCase())
        .firstOrNull;
    if (uri == null || type == null) {
      return bad(MalformedReason.invalidField);
    }
    final q = uri.queryParameters;
    final label = Uri.decodeComponent(uri.path.replaceFirst('/', ''));
    final colon = label.indexOf(':');
    final prefix = colon < 0 ? null : label.substring(0, colon).trim();
    final secret = (q['secret'] ?? '').toUpperCase();
    final digits = int.tryParse(q['digits'] ?? '6');
    final period = int.tryParse(q['period'] ?? '30');
    final counter = int.tryParse(q['counter'] ?? '');
    final algorithm = (q['algorithm'] ?? 'SHA1').toUpperCase();
    final valid =
        RegExp(r'^[A-Z2-7]+=*$').hasMatch(secret) &&
        (digits == 6 || digits == 7 || digits == 8) &&
        period != null &&
        period > 0 &&
        const {'SHA1', 'SHA256', 'SHA512'}.contains(algorithm) &&
        (type == OtpType.totp || counter != null);
    if (!valid) {
      return bad(
        secret.isEmpty
            ? MalformedReason.missingField
            : MalformedReason.invalidField,
      );
    }
    return OtpAuthContent(
      account: (colon < 0 ? label : label.substring(colon + 1)).trim(),
      secret: secret,
      type: type,
      issuer: q['issuer'] ?? prefix,
      labelIssuer: prefix != null && prefix != q['issuer'] ? prefix : null,
      algorithm: algorithm,
      digits: digits!,
      period: period,
      counter: counter,
    );
  }
}
