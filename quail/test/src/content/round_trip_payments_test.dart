import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final registry = ContentRegistry.standard();

  test('payments, links and phones round-trip', () {
    const epc = EpcPaymentContent(
      name: 'Red Cross',
      iban: 'BE72000000001616',
      bic: 'BPOTBEB1',
      amountCents: 123456,
      text: 'Urgency fund',
    );
    final read = registry.parse(epc.toPayload()) as EpcPaymentContent;
    expect(
      (read.iban, read.amountCents, read.text),
      ('BE72000000001616', 123456, 'Urgency fund'),
    );
    final pay = registry.parse(
      const CryptoPaymentContent(
        'bitcoin',
        'bc1qw508d6qejxtdg4y5r3zarvary0c5xw7kv8f3t4',
        amount: '0.5',
        label: 'Q&A',
      ).toPayload(),
    ) as CryptoPaymentContent;
    expect((pay.amount, pay.label), ('0.5', 'Q&A'));
    expect(
      (registry.parse(
        const PhoneContent('+4930123').toPayload(),
      ) as PhoneContent).number,
      '+4930123',
    );
    expect(
      registry.parse(UrlContent(Uri.parse('https://a.example/x')).toPayload()),
      isA<UrlContent>(),
    );
    expect(
      registry.parse(DeepLinkContent(Uri.parse('myapp://open/1')).toPayload()),
      isA<DeepLinkContent>(),
    );
    expect(
      registry.parse(const TextContent('hello: world').toPayload()),
      isA<TextContent>(),
    );
  });
}
