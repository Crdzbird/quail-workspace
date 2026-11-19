import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/content/wifi_security.dart';
import 'package:quail/src/guard/checksums.dart';
import 'package:quail/src/guard/guard_code.dart';
import 'package:quail/src/guard/guard_finding.dart';
import 'package:quail/src/guard/url_checks.dart';

const Set<String> _bech32Prefixes = {'bc1', 'tb1', 'ltc1', 'tltc1'};

/// Advisory, offline checks of scanned content (R20, ADR 0012). It never
/// blocks, opens or fetches anything; the app decides what to do.
final class ContentGuard {
  /// Creates a guard that allows links with [allowedSchemes].
  const factory({Set<String> allowedSchemes}) = ContentGuard._;

  const new _({this.allowedSchemes = const {'https'}});

  /// Schemes accepted without a `schemeNotAllowed` finding.
  final Set<String> allowedSchemes;

  /// Findings for [content]; [fresh] is false for results carried over
  /// from an earlier frame.
  List<GuardFinding> check(QrContent content, {bool fresh = true}) => [
    if (!fresh) const GuardFinding(GuardCode.staleContent, 'not in this frame'),
    ...switch (content) {
      UrlContent(:final uri) => checkUrl(
        uri,
        content.toPayload(),
        allowedSchemes,
      ),
      DeepLinkContent(:final uri) => checkUrl(
        uri,
        content.toPayload(),
        allowedSchemes,
      ),
      ContactContent(:final url?) => _contactUrl(url),
      EpcPaymentContent(:final iban, :final bic) => [
        if (!validIban(iban))
          GuardFinding(GuardCode.invalidIban, iban.substring(0, 2)),
        if (bic != null && !validBic(bic))
          const GuardFinding(GuardCode.invalidBic, 'BIC'),
      ],
      CryptoPaymentContent(:final scheme, :final address) => _crypto(
        scheme,
        address,
      ),
      OtpAuthContent() => _otp(content),
      WifiContent(:final security) => [
        if (security == WifiSecurity.none)
          const GuardFinding(GuardCode.openNetwork, 'no password'),
        if (security == WifiSecurity.wep)
          const GuardFinding(GuardCode.weakWifiSecurity, 'WEP'),
      ],
      MalformedContent(:final format, :final reason) => [
        GuardFinding(GuardCode.malformedContent, '$format: ${reason.name}'),
      ],
      _ => const <GuardFinding>[],
    },
  ];

  List<GuardFinding> _contactUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri == null ? const [] : checkUrl(uri, url, allowedSchemes);
  }

  List<GuardFinding> _crypto(String scheme, String address) {
    final lower = address.toLowerCase();
    if (_bech32Prefixes.any(lower.startsWith)) {
      return [
        if (!validBech32(address))
          GuardFinding(GuardCode.invalidAddressChecksum, scheme),
      ];
    }
    return [GuardFinding(GuardCode.checksumNotVerified, scheme)];
  }

  List<GuardFinding> _otp(OtpAuthContent otp) {
    final label = otp.labelIssuer;
    return [
      if (label != null && otp.issuer != null)
        GuardFinding(GuardCode.issuerMismatch, '$label / ${otp.issuer}'),
    ];
  }
}
