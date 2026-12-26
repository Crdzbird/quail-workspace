import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/showcase/labelled_code.dart';

const MatterSetupContent _matter = MatterSetupContent(
  vendorId: 0xFFF1,
  productId: 0x8000,
  discriminator: 3840,
  passcode: 20202021,
);

final String _bill = const SwissQrBill(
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

Widget _paid(String name, QrContent content) {
  final data = content.toPayload();
  return labelledCode(
    name,
    QuailCode(data: data, logo: QuailLogo.forContent(data)),
  );
}

/// Payment and device codes built with quail.
Widget paymentsDemo() => Wrap(
  spacing: 16,
  runSpacing: 16,
  children: [
    _paid(
      'Pix',
      EmvCodes.pix(
        key: 'pix@example.com',
        name: 'Quail Cafe',
        city: 'Sao Paulo',
        amount: '12.50',
      ),
    ),
    _paid('PromptPay', EmvCodes.promptPay(phone: '0812345678')),
    _paid('UPI', const UpiPaymentContent('shop@okbank', amount: '250.00')),
    labelledCode(
      'Swiss QR-bill',
      QuailCode(
        data: _bill,
        encodeOptions: const EncodeOptions(boostEcc: false),
        logo: QuailLogo.swissCross(),
      ),
    ),
    labelledCode(
      'Matter ${_matter.manualCode}',
      QuailCode(data: _matter.toPayload()),
    ),
  ],
);
