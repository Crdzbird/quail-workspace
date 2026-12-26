import 'package:quail/quail.dart';
import 'package:quail/src/matter/verhoeff.dart';
import 'package:test/test.dart';

QrContent _parse(String text) => ContentRegistry.standard().parse(text);

const SwissAddress _creditor = SwissAddress(
  'Robert Schneider AG',
  street: 'Rue du Lac',
  building: '1268',
  postalCode: '2501',
  town: 'Biel',
  country: 'CH',
);

void main() {
  test('reference checks match the published examples', () {
    expect(ibanValid('CH93 0076 2011 6238 5295 7'), isTrue);
    expect(ibanValid('CH4431999123000889012'), isTrue);
    expect(ibanValid('CH4431999123000889013'), isFalse);
    expect(qrrValid('21 00000 00003 13947 14300 09017'), isTrue);
    expect(qrrValid('210000000003139471430009018'), isFalse);
    expect(scorValid('RF18 5390 0754 7034'), isTrue);
    expect(scorValid('RF19 5390 0754 7034'), isFalse);
  });

  test('QR-bills round trip with 31 lines', () {
    const bill = SwissQrBill(
      iban: 'CH4431999123000889012',
      creditor: _creditor,
      amount: '1949.75',
      referenceType: 'QRR',
      reference: '210000000003139471430009017',
      message: 'Order of 15 June',
    );
    final lines = bill.toPayload().split('\n');
    expect(lines, hasLength(31));
    expect(lines.take(4), ['SPC', '0200', '1', 'CH4431999123000889012']);
    expect(lines[30], 'EPD');
    expect(_parse(bill.toPayload()), bill);
    final bad = bill.toPayload().replaceFirst('009017', '009018');
    expect(_parse(bad), isA<MalformedContent>());
  });

  test('Matter codes decode to the published test device', () {
    final c = _parse('MT:Y.K9042C00KA0648G00') as MatterSetupContent;
    expect((c.vendorId, c.productId), (0xFFF1, 0x8000));
    expect((c.discriminator, c.passcode), (3840, 20202021));
    expect(c.manualCode, '34970112332');
    expect(c.toPayload(), 'MT:Y.K9042C00KA0648G00');
    expect(c.passcodeAllowed, isTrue);
    expect(_parse('MT:!!!'), isA<MalformedContent>());
  });

  test('custom flows give 21 digit manual codes', () {
    const c = MatterSetupContent(
      vendorId: 0xFFF1,
      productId: 0x8000,
      discriminator: 3840,
      passcode: 12345678,
      flow: 2,
    );
    expect(c.passcodeAllowed, isFalse);
    expect(c.manualCode, hasLength(21));
    expect(c.manualCode.substring(10, 20), '6552132768');
    expect(verhoeffDigit('236'), 3);
    expect(_parse(c.toPayload()), c);
  });
}
