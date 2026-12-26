import 'package:quail/quail.dart';
import 'package:test/test.dart';

List<QrAction> _for(String payload) => actionsFor(
  ContentRegistry.standard().parse(payload),
  now: DateTime.utc(2027, 1, 2, 3, 4, 5),
);

void main() {
  test('links open with a safety preview', () {
    final [open, copy] = _for('http://example.com');
    expect(open.kind, QrActionKind.open);
    expect(open.link!.risks, {QrLinkRisk.notHttps});
    expect((copy.kind, copy.text), (QrActionKind.copy, 'http://example.com'));
  });

  test('phones, mail and maps open the right URI', () {
    expect(_for('tel:+15550100').map((a) => '${a.kind.name} ${a.uri}'), [
      'call tel:+15550100',
      'message sms:+15550100',
      'copy null',
    ]);
    expect(_for('mailto:a@b.com').single.kind, QrActionKind.email);
    expect(_for('geo:41.39,2.17').single.uri!.scheme, 'geo');
  });

  test('Wi-Fi gives its payload and password', () {
    final [join, copy] = _for('WIFI:T:WPA;S:quail;P:hello;;');
    expect(join.kind, QrActionKind.joinWifi);
    expect(join.text, contains('S:quail'));
    expect(copy.text, 'hello');
  });

  test('contacts become vCard files', () {
    final add = _for('MECARD:N:Ada Quail;TEL:+34600000000;;').single;
    expect(
      (add.kind, add.fileName, add.mimeType),
      (QrActionKind.addContact, 'contact.vcf', 'text/vcard'),
    );
    expect(add.fileText, startsWith('BEGIN:VCARD'));
    expect(add.fileText, contains('Ada Quail'));
  });

  test('events become iCalendar files with UID and DTSTAMP', () {
    final add = _for(
      'BEGIN:VEVENT\nSUMMARY:Launch\nDTSTART:20270115T100000Z\nEND:VEVENT',
    ).single;
    final lines = add.fileText!.split('\r\n');
    expect(lines.take(4), [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//quail//EN',
      'BEGIN:VEVENT',
    ]);
    expect(lines, contains(matches(RegExp(r'^UID:[0-9a-f]{8}@quail$'))));
    expect(lines, contains('DTSTAMP:20270102T030405Z'));
    expect(lines, contains('SUMMARY:Launch'));
    expect(lines.where((l) => l.isNotEmpty).last, 'END:VCALENDAR');
  });

  test('plain text can be copied', () {
    expect(_for('just words').single.text, 'just words');
  });
}
