import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const _vcard =
    'BEGIN:VCARD\r\nVERSION:3.0\r\nFN:Ada Quail\r\nTEL:+34 600 000 000\r\n'
    'EMAIL:ada@example.com\r\nORG:Quail Labs\r\nEND:VCARD';

Future<void> main() async {
  await useCore();
  const optimizer = QrPayloadOptimizer();

  test('a URL in capitals drops a version', () {
    final s = optimizer.optimize('https://example.com/');
    expect(s.text, 'HTTPS://EXAMPLE.COM');
    expect(s.before.version, 2);
    expect(s.after.version, 1);
    expect(s.smaller, isTrue);
    expect(s.modulesSaved, 25 * 25 - 21 * 21);
    expect(s.changes, ['URL in capitals where case does not matter']);
  });

  test('paths keep their case unless told they ignore it', () {
    expect(
      optimizer.optimize('https://Example.com:443/Menu?id=7').text,
      'HTTPS://EXAMPLE.COM/Menu?id=7',
    );
    expect(
      const QrPayloadOptimizer(caseInsensitivePath: true)
          .optimize('https://example.com/menu/7')
          .text,
      'HTTPS://EXAMPLE.COM/MENU/7',
    );
    expect(optimizer.optimize('http://a.b:8080/x').text, 'HTTP://A.B:8080/x');
  });

  test('a vCard becomes a MeCard with every field', () {
    final s = optimizer.optimize(_vcard);
    expect(s.text, startsWith('MECARD:'));
    expect(s.after.version, lessThan(s.before.version));
    final back = ContentRegistry.standard().parse(s.text) as ContactContent;
    expect(back.name, 'Ada Quail');
    expect(back.organization, 'Quail Labs');
    expect(back.emails, ['ada@example.com']);
  });

  test('phone links keep only digits, and a saving may buy correction', () {
    final s = optimizer.optimize('tel:+1 (555) 010-4477');
    expect(s.text, 'TEL:+15550104477');
    expect(s.after.version, lessThanOrEqualTo(s.before.version));
    expect(s.strongerLevel == null || s.strongerLevel!.index > 1, isTrue);
  });

  test('text without a cheaper form is left alone', () {
    final s = optimizer.optimize('hello quail');
    expect(s.text, 'hello quail');
    expect(s.changes, isEmpty);
    expect(s.smaller, isFalse);
  });
}
