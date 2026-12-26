import 'package:quail_trust/quail_trust.dart';
import 'package:quail_trust/src/base45.dart';
import 'package:test/test.dart';

final List<int> _seed = List.generate(32, (i) => i * 11 + 5);

String _edit(String sealed, int at, int Function(int) change) {
  final bytes = base45Decode(sealed.substring(6))!;
  bytes[at < 0 ? bytes.length + at : at] = change(
    bytes[at < 0 ? bytes.length + at : at],
  );
  return 'QSEAL:${base45Encode(bytes)}';
}

void main() {
  test('a sealed payload opens for its recipient only', () async {
    final ana = await QrRecipient.fromSeed(_seed);
    final sealed = await QrSealer(ana.publicKey).seal('Door code: 4711');
    expect(sealed, startsWith('QSEAL:'));
    expect(sealed, isNot(contains('4711')));
    final opened = await ana.open(sealed);
    expect(
      (opened.status, opened.payload),
      (QrSealStatus.opened, 'Door code: 4711'),
    );
    final again = await QrSealer(ana.publicKey).seal('Door code: 4711');
    expect(again, isNot(sealed));
    final restored = await QrRecipient.fromSeed(await ana.seed());
    expect((await restored.open(again)).payload, 'Door code: 4711');
    final ben = await QrRecipient.generate();
    final other = await ben.open(sealed);
    expect((other.status, other.payload), (QrSealStatus.notForYou, null));
  });

  test('changed bytes are caught', () async {
    final ana = await QrRecipient.fromSeed(_seed);
    final sealed = await QrSealer(ana.publicKey).seal('Locker 12, PIN 9031');
    Future<QrSealStatus> statusOf(int at, int Function(int) f) async =>
        (await ana.open(_edit(sealed, at, f))).status;
    expect(await statusOf(40, (b) => b ^ 1), QrSealStatus.tampered);
    expect(await statusOf(-1, (b) => b ^ 0x80), QrSealStatus.tampered);
    expect(await statusOf(9, (b) => b ^ 4), QrSealStatus.tampered);
    expect(await statusOf(2, (b) => b ^ 4), QrSealStatus.notForYou);
    expect(await statusOf(0, (b) => 2), QrSealStatus.malformed);
    final bytes = base45Decode(sealed.substring(6))!
      ..setRange(5, 37, List.filled(32, 0));
    final lowOrder = 'QSEAL:${base45Encode(bytes)}';
    expect((await ana.open(lowOrder)).status, QrSealStatus.tampered);
  });

  test('cut payloads and other text are refused', () async {
    final ana = await QrRecipient.fromSeed(_seed);
    final sealed = await QrSealer(ana.publicKey).seal('Locker 12, PIN 9031');
    Future<QrSealStatus> statusOf(String text) async =>
        (await ana.open(text)).status;
    final short = sealed.substring(0, sealed.length - 3);
    expect(await statusOf(short), QrSealStatus.tampered);
    final odd = sealed.substring(0, sealed.length - 2);
    expect(await statusOf(odd), QrSealStatus.malformed);
    expect(await statusOf(sealed.substring(0, 60)), QrSealStatus.malformed);
    expect(await statusOf('QSEAL:'), QrSealStatus.malformed);
    expect(
      await statusOf('qseal:${sealed.substring(6)}'),
      QrSealStatus.notSealed,
    );
    expect(await statusOf('Locker 12'), QrSealStatus.notSealed);
  });
}
