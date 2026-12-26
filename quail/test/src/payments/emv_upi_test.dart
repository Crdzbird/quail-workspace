import 'package:quail/quail.dart';
import 'package:quail/src/payments/crc16.dart';
import 'package:test/test.dart';

QrContent _parse(String text) => ContentRegistry.standard().parse(text);

void main() {
  test('the CRC matches the CRC-16/CCITT-FALSE check value', () {
    expect(emvCrc('123456789'), '29B1');
  });

  test('Pix codes round trip and expose the key', () {
    final pix = EmvCodes.pix(
      key: 'pix@example.com',
      name: 'Quail Cafe',
      city: 'Sao Paulo',
      amount: '12.50',
    );
    final payload = pix.toPayload();
    expect(payload, startsWith('000201'));
    expect(payload, contains('br.gov.bcb.pix'));
    final read = _parse(payload) as EmvMerchantContent;
    expect(read.pixKey, 'pix@example.com');
    expect((read.merchantName, read.merchantCity), ('Quail Cafe', 'Sao Paulo'));
    expect((read.amount, read.currency, read.country), ('12.50', '986', 'BR'));
    expect(read, pix);
  });

  test('PromptPay phones become 13 digit targets', () {
    final pp = EmvCodes.promptPay(phone: '081-234-5678', amount: '100');
    final read = _parse(pp.toPayload()) as EmvMerchantContent;
    expect(read.promptPayTarget, '0066812345678');
    expect(read.field(1), '12');
    expect(
      (_parse(
        EmvCodes.promptPay(taxId: '1234567890123').toPayload(),
      ) as EmvMerchantContent).promptPayTarget,
      '1234567890123',
    );
    expect(EmvCodes.promptPay, throwsArgumentError);
  });

  test('a wrong checksum is malformed', () {
    final payload = EmvCodes.pix(key: 'k', name: 'n', city: 'c').toPayload();
    final broken = '${payload.substring(0, payload.length - 1)}0';
    final read = _parse(broken == payload ? '${payload}X' : broken);
    expect(read, isA<MalformedContent>());
  });

  test('UPI requests round trip', () {
    const upi = UpiPaymentContent(
      'shop@okbank',
      name: 'Quail Shop',
      amount: '250.00',
      note: 'Order 42',
    );
    expect(
      upi.toPayload(),
      'upi://pay?pa=shop%40okbank&pn=Quail%20Shop&am=250.00&cu=INR'
      '&tn=Order%2042',
    );
    expect(_parse(upi.toPayload()), upi);
    expect(_parse('upi://pay?pn=x'), isA<MalformedContent>());
  });
}
