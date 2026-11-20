import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final registry = ContentRegistry.standard();
  T read<T extends QrContent>(String text) => registry.parse(text) as T;

  test('reads the EPC069-12 example and both line endings', () {
    const lf =
        'BCD\n002\n1\nSCT\nBPOTBEB1\nRed Cross of Belgium\n'
        'BE72000000001616\nEUR1\nCHAR\n\nUrgency fund';
    final epc = read<EpcPaymentContent>(lf);
    expect((epc.bic, epc.amountCents, epc.purpose), ('BPOTBEB1', 100, 'CHAR'));
    expect(
      read<EpcPaymentContent>(lf.replaceAll('\n', '\r\n')).name,
      'Red Cross of Belgium',
    );
    expect(epc.toString(), isNot(contains('BE72')));
  });

  test('reads common real-world shapes', () {
    final wifi = read<WifiContent>(r'WIFI:S:My\;Net;T:WPA2;P:p\:ss;;');
    expect(
      (wifi.ssid, wifi.security, wifi.password),
      ('My;Net', WifiSecurity.wpa, 'p:ss'),
    );
    expect(wifi.toString(), isNot(contains('p:ss')));
    expect(read<WifiContent>('WIFI:S:open;;').security, WifiSecurity.none);
    expect(
      read<ContactContent>('MECARD:N:Doe,Jane;TEL:123;;').name,
      'Jane Doe',
    );
    final card = read<ContactContent>(
      'BEGIN:VCARD\r\nVERSION:4.0\r\nN:Doe;John;;;\r\nTEL;TYPE=cell:+1 555\r\n'
      'NOTE:long\r\n  line\r\nADR:;;Main St 1;Town;;;\r\nEND:VCARD',
    );
    expect(
      (card.name, card.note, card.address),
      ('John Doe', 'long line', 'Main St 1, Town'),
    );
    expect(card.phones, ['+1 555']);
    expect(read<SmsContent>('SMSTO:+123:hi there').body, 'hi there');
    expect(
      read<EmailContent>('MATMSG:TO:a@b.co;SUB:Hi;BODY:Yo;;').subject,
      'Hi',
    );
    expect(read<GeoContent>('geo:48.2,16.3,200;crs=wgs84').altitude, 200);
    final otp = read<OtpAuthContent>(
      'otpauth://hotp/Bank:me?secret=abc234&counter=4&issuer=Bank',
    );
    expect(
      (otp.type, otp.counter, otp.secret, otp.labelIssuer),
      (OtpType.hotp, 4, 'ABC234', null),
    );
    expect(otp.toString(), isNot(contains('ABC234')));
    final event = read<CalendarContent>(
      'BEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY:Talk\nDTSTART:20261119\n'
      'END:VEVENT\nEND:VCALENDAR',
    );
    expect(event.start, DateTime(2026, 11, 19));
    expect(
      read<DeepLinkContent>('intent://scan/#Intent;scheme=zxing;end')
          .uri
          .scheme,
      'intent',
    );
    expect(
      read<CryptoPaymentContent>(
        'ethereum:0xfb6916095ca1df60bb79Ce92ce3ea74c37c5d359?value=2.014e18',
      ).amount,
      '2.014e18',
    );
  });
}
