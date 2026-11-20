import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  final registry = ContentRegistry.standard();
  T read<T extends QrContent>(String text) => registry.parse(text) as T;

  test('broken content of a known shape is malformed, never thrown', () {
    MalformedReason why(String text) => read<MalformedContent>(text).reason;
    expect(why(r'WIFI:S:x;P:dangling\'), MalformedReason.badEncoding);
    expect(why('WIFI:T:WPA;P:secret;;'), MalformedReason.missingField);
    expect(why('WIFI:T:ROT13;S:x;;'), MalformedReason.invalidField);
    expect(why('MECARD:TEL:1;;'), MalformedReason.missingField);
    expect(why(r'MECARD:N:x\'), MalformedReason.badEncoding);
    expect(why('BEGIN:VCARD\nTEL:1'), MalformedReason.missingField);
    expect(why('BEGIN:VCARD\nTEL:1\nEND:VCARD'), MalformedReason.missingField);
    expect(
      why('BEGIN:VCARD\n${'NOTE:x\n' * 300}END:VCARD'),
      MalformedReason.tooLarge,
    );
    expect(why('BEGIN:VEVENT\nSUMMARY:x'), MalformedReason.missingField);
    expect(
      why('BEGIN:VEVENT\nDTSTART:20261340\nEND:VEVENT'),
      MalformedReason.invalidField,
    );
    expect(
      why('BEGIN:VEVENT\n${'X:y\n' * 70}END:VEVENT'),
      MalformedReason.tooLarge,
    );
    expect(
      why('BCD\n003\n1\nSCT\n\nN\nBE72000000001616'),
      MalformedReason.invalidField,
    );
    expect(
      why('BCD\n002\n1\nSCT\n\nN\nBE72000000001616\nEUR0.00'),
      MalformedReason.invalidField,
    );
    expect(why('BCD\n${'x\n' * 20}'), MalformedReason.tooLarge);
    expect(why('otpauth://totp/x?secret=1'), MalformedReason.invalidField);
    expect(why('otpauth://totp/x'), MalformedReason.missingField);
    expect(why('otpauth://push/x?secret=AB'), MalformedReason.invalidField);
    expect(why('geo:91,0'), MalformedReason.invalidField);
    expect(why('tel:call-me'), MalformedReason.invalidField);
    expect(why('tel:%E0%A4%A'), MalformedReason.badEncoding);
    expect(why('sms:abc'), MalformedReason.invalidField);
    expect(why('mailto:not-an-address'), MalformedReason.invalidField);
    expect(why(r'MATMSG:TO:x\'), MalformedReason.invalidField);
    expect(why('bitcoin:short'), MalformedReason.invalidField);
    expect(why('https://exa mple.com'), MalformedReason.invalidField);
    expect(why('https://${'a' * 5000}.com'), MalformedReason.tooLarge);
    expect(why('x' * (maxPayloadLength + 1)), MalformedReason.tooLarge);
    expect(read<TextContent>('nothing: special').text, 'nothing: special');
    expect(read<TextContent>('custom:thing').text, 'custom:thing');
  });

  test('apps register parsers that win by priority', () {
    final custom = ContentRegistry()
      ..register(const _Ticket(), name: 'ticket', priority: 5)
      ..register(const _Boom(), name: 'boom', priority: 9);
    expect(custom.parse('TICKET-1'), isA<TextContent>());
    expect((custom.parse('BOOM') as MalformedContent).format, 'boom');
  });
}

final class _Ticket implements ContentParser {
  const new();
  @override
  QrContent? parse(String text) =>
      text.startsWith('TICKET') ? TextContent('T:$text') : null;
}

final class _Boom implements ContentParser {
  const new();
  @override
  QrContent? parse(String text) =>
      text == 'BOOM' ? throw StateError('x') : null;
}
