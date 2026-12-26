import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

void main() {
  testWidgets('a QR-bill with its Swiss cross reads back', (tester) async {
    final bill = const SwissQrBill(
      iban: 'CH4431999123000889012',
      creditor: SwissAddress(
        'Robert Schneider AG',
        street: 'Rue du Lac',
        building: '1268',
        postalCode: '2501',
        town: 'Biel',
        country: 'CH',
      ),
      amount: '1949.75',
      referenceType: 'QRR',
      reference: '210000000003139471430009017',
    ).toPayload();
    expect(QrIcon.forContent(bill), QrIcon.swissCross);
    final read = await tester.runAsync(() async {
      final png = await codePng(
        QuailCode(
          data: bill,
          encodeOptions: const EncodeOptions(boostEcc: false),
          logo: QuailLogo.swissCross(),
        ),
        size: 600,
      );
      return await scanImage(png);
    });
    expect(read!.results.single.text, bill);
  });
}
