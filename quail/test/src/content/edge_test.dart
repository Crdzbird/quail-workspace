import 'package:quail/quail.dart';
import 'package:quail/src/content/field_codec.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final registry = ContentRegistry.standard();

  test('payload builders cover optional fields', () {
    expect(
      const MalformedContent(
        'wifi',
        MalformedReason.badEncoding,
        'raw',
      ).toPayload(),
      'raw',
    );
    final event = CalendarContent(
      'Talk',
      DateTime.utc(2026, 11, 19, 9),
      end: DateTime.utc(2026, 11, 19, 10),
    );
    expect(event.toPayload(), contains('DTEND:20261119T100000Z'));
    final read = registry.parse(event.toPayload()) as CalendarContent;
    expect(read.end, DateTime.utc(2026, 11, 19, 10));
    const otp = OtpAuthContent(account: 'me', secret: 'AB', type: OtpType.hotp);
    expect(otp.toPayload(), startsWith('otpauth://hotp/me?'));
    expect(otp.toPayload(), contains('counter=0'));
  });

  test('broken end times and escaped keys', () {
    final bad = registry.parse(
      'BEGIN:VEVENT\nDTSTART:20261119\nDTEND:x\nEND:VEVENT',
    );
    expect((bad as MalformedContent).reason, MalformedReason.invalidField);
    expect(splitFields(r'A\:B:value;C:d;'), {
      r'A\:B': ['value'],
      'C': ['d'],
    });
  });
}
