import 'package:quail/quail.dart';
import 'package:quail/src/guard/checksums.dart';
import 'package:test/test.dart';

void main() {
  const guard = ContentGuard();
  final registry = ContentRegistry.standard();
  Set<GuardCode> codes(String text, {bool fresh = true}) => {
    for (final f in guard.check(registry.parse(text), fresh: fresh)) f.code,
  };

  test('links', () {
    expect(codes('https://example.com/@user'), isEmpty);
    expect(codes('http://example.com'), {GuardCode.insecureScheme});
    expect(codes('https://paypal.com@evil.example/x'), {
      GuardCode.userInfoInUrl,
    });
    expect(codes('https://192.168.0.1/login'), {GuardCode.ipAddressHost});
    expect(codes('https://[::1]/'), {GuardCode.ipAddressHost});
    expect(codes('https://xn--pypal-4ve.com'), {GuardCode.punycodeHost});
    expect(codes('https://pаypal.com'), {
      GuardCode.nonAsciiHost,
      GuardCode.mixedScriptHost,
    });
    expect(codes('https://bit.ly/abc'), {GuardCode.urlShortener});
    expect(
      codes('https://p%D0%B0ypal.com'),
      contains(GuardCode.mixedScriptHost),
    );
    expect(codes('https://a%zz.com'), isEmpty);
    expect(codes('https://a%FF.com'), {GuardCode.nonAsciiHost});
    expect(codes('https://go.bit.ly/abc'), {GuardCode.urlShortener});
    expect(codes('intent://x#Intent;scheme=http;end'), {
      GuardCode.dangerousScheme,
      GuardCode.schemeNotAllowed,
    });
    expect(codes('myapp://pay?to=1'), {GuardCode.schemeNotAllowed});
    expect(
      const ContentGuard(allowedSchemes: {'https', 'myapp'})
          .check(registry.parse('myapp://pay')),
      isEmpty,
    );
    expect(
      guard.check(DeepLinkContent(Uri.parse('javascript:alert(1)'))).first.code,
      GuardCode.dangerousScheme,
    );
    expect(codes('MECARD:N:A;URL:http://a.example;;'), {
      GuardCode.insecureScheme,
    });
    expect(codes('https://example.com', fresh: false), {
      GuardCode.staleContent,
    });
  });

  test('payments', () {
    expect(validIban('BE72000000001616'), isTrue);
    expect(validIban('GB82 WEST 1234 5698 7654 32'), isTrue);
    expect(validIban('GB82WEST12345698765433'), isFalse);
    expect(validIban('nonsense'), isFalse);
    expect(validBic('BPOTBEB1'), isTrue);
    expect(validBic('DEUTDEFF500'), isTrue);
    expect(validBic('bpot'), isFalse);
    const epc = 'BCD\n002\n1\nSCT\nBPOT\nN\nBE72000000001617\nEUR1';
    expect(codes(epc), {GuardCode.invalidIban, GuardCode.invalidBic});
    expect(validBech32('BC1QW508D6QEJXTDG4Y5R3ZARVARY0C5XW7KV8F3T4'), isTrue);
    expect(
      validBech32(
        'bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0',
      ),
      isTrue,
    );
    expect(validBech32('bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t5'), isFalse);
    expect(validBech32('Bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4'), isFalse);
    expect(validBech32('bc1b'), isFalse);
    expect(validBech32('bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3tb'), isFalse);
    expect(
      codes('bitcoin:bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4'),
      isEmpty,
    );
    expect(codes('bitcoin:bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t5'), {
      GuardCode.invalidAddressChecksum,
    });
    expect(codes('ethereum:0xfb6916095ca1df60bb79Ce92ce3ea74c37c5d359'), {
      GuardCode.checksumNotVerified,
    });
  });

  test('accounts, networks and malformed content', () {
    expect(codes('otpauth://totp/Google:me?secret=AB&issuer=Evil'), {
      GuardCode.issuerMismatch,
    });
    expect(codes('otpauth://totp/Bank:me?secret=AB&issuer=Bank'), isEmpty);
    expect(codes('WIFI:S:cafe;;'), {GuardCode.openNetwork});
    expect(codes('WIFI:T:WEP;S:x;P:12345;;'), {GuardCode.weakWifiSecurity});
    final finding = guard.check(registry.parse('WIFI:T:WPA;;')).single;
    expect(finding.code, GuardCode.malformedContent);
    expect(finding.severity, GuardSeverity.warning);
    expect(finding.toString(), contains('malformedContent'));
    expect(codes('plain words'), isEmpty);
  });
}
