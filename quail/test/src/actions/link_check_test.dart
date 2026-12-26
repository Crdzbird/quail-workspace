import 'package:quail/quail.dart';
import 'package:test/test.dart';

Set<QrLinkRisk> _risks(String link) => QrLinkCheck.of(Uri.parse(link)).risks;

void main() {
  test('a plain https link is clean', () {
    final check = QrLinkCheck.of(Uri.parse('https://example.com/menu'));
    expect(check.clean, isTrue);
    expect(check.host, 'example.com');
  });

  test('common tricks are flagged', () {
    expect(_risks('http://example.com'), {QrLinkRisk.notHttps});
    expect(_risks('javascript:alert(1)'), {QrLinkRisk.scriptScheme});
    expect(_risks('data:text/html,hi'), {QrLinkRisk.scriptScheme});
    expect(_risks('https://bank.com@evil.example/login'), {
      QrLinkRisk.userInfo,
    });
    expect(_risks('https://203.0.113.7/pay'), {QrLinkRisk.ipAddress});
    expect(_risks('https://[2001:db8::1]/'), {QrLinkRisk.ipAddress});
    expect(_risks('https://xn--pple-43d.com'), {QrLinkRisk.lookAlikeHost});
    expect(_risks('https://example.com:8443/'), {QrLinkRisk.unusualPort});
    expect(_risks('http://bank.com@203.0.113.7:8080'), {
      QrLinkRisk.notHttps,
      QrLinkRisk.userInfo,
      QrLinkRisk.ipAddress,
      QrLinkRisk.unusualPort,
    });
  });

  test('a non-ASCII host is a look-alike risk', () {
    final made = Uri(scheme: 'https', host: '\u0430pple.com');
    final parsed = Uri.parse('https://\u0430pple.com/login');
    for (final uri in [made, parsed]) {
      expect(QrLinkCheck.of(uri).risks, {QrLinkRisk.lookAlikeHost});
    }
  });
}
