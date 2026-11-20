import 'dart:math';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _special =
    r'\;,:"'
    '\n?&=#%+ äé漢字\u{1F426}';

int _unit(Random rng) => rng.nextInt(4) == 0
    ? _special.codeUnitAt(rng.nextInt(_special.length))
    : 97 + rng.nextInt(26);

String _random(Random rng, int length) =>
    String.fromCharCodes([for (var i = 0; i < length; i++) _unit(rng)])
        .replaceAll(RegExp(r'[\uD800-\uDFFF]'), 'x');

Future<void> main() async {
  await useCore();
  final registry = ContentRegistry.standard();
  final rng = Random(6);

  test('every builder reads back through the registry', () {
    for (var i = 0; i < 300; i++) {
      final a = _random(rng, 1 + rng.nextInt(20));
      final b = _random(rng, 1 + rng.nextInt(40));
      final wifi = WifiContent(a, password: b, hidden: i.isEven);
      final w = registry.parse(wifi.toPayload()) as WifiContent;
      expect((w.ssid, w.password, w.hidden), (a, b, i.isEven));
      final sms = registry.parse(SmsContent('+15550100', body: b).toPayload());
      expect((sms as SmsContent).body, b);
      final mail = registry.parse(
        EmailContent(const ['a@example.com'], subject: a, body: b).toPayload(),
      ) as EmailContent;
      expect((mail.subject, mail.body), (a, b));
      for (final format in ContactFormat.values) {
        final card = ContactContent(
          a.trim().isEmpty ? 'x' : a,
          phones: const ['+15550100'],
          note: b,
          format: format,
        );
        final read = registry.parse(card.toPayload()) as ContactContent;
        expect(read.note, b, reason: format.name);
        expect(read.phones, ['+15550100']);
      }
      final event = registry.parse(
        CalendarContent(
          a,
          DateTime.utc(2026, 11, 19, 9),
          location: b,
        ).toPayload(),
      ) as CalendarContent;
      expect(
        (event.summary, event.location, event.start),
        (a, b, DateTime.utc(2026, 11, 19, 9)),
      );
      final geo = registry.parse(GeoContent(48.2, 16.37, query: b).toPayload());
      expect((geo as GeoContent).query, b);
      final otp = registry.parse(
        OtpAuthContent(
          account: a,
          issuer: 'Quail',
          secret: 'JBSWY3DPEHPK3PXP',
        ).toPayload(),
      ) as OtpAuthContent;
      expect(
        (otp.account, otp.issuer, otp.labelIssuer),
        (a.trim(), 'Quail', null),
      );
    }
  });
}
