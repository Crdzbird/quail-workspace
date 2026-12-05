import 'package:quail/quail.dart';
import 'package:quail/src/random/mix32.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/golden_case.dart';

const _url = 'https://example.com/fingerprint';

Future<void> main() async {
  await useCore();

  test('the generator gives the same numbers on every platform', () {
    final m = Mix32(42);
    expect(
      [for (var i = 0; i < 4; i++) m.next()],
      [310834301, 4213354605, 2761216331, 2056214956],
    );
  });

  test('a seed gives the same look, colours and geometry everywhere', () {
    final look = _url.randomLook(seed: 42, logo: true);
    final code = QrEncoder(options: look.encodeOptions).encode(_url);
    final ir = QrRenderer(style: look.style).geometry(code).ir;
    expect(fnv1a64(ir), '6e5a1b3ae1567966');
    final unpadded = _url.randomLook(
      seed: 42,
      logo: true,
      options: const QrRandomOptions(outerPadding: 0),
    );
    expect(unpadded.style.outerPadding, 0);
    expect(
      fnv1a64(QrRenderer(style: unpadded.style).geometry(code).ir),
      '08a7205e065bf8f1',
    );
    expect(
      [
        look.colors.background,
        ...look.colors.fills,
        look.colors.eyes,
      ].map((c) => c.argb.toRadixString(16)),
      ['ffffffff', 'ff3f1232', 'ff601976', 'ff2b1c5f', 'ff4a1c2e'],
    );
    expect(look.colors.mode, QrFillMode.palette);
    expect(look.style.paletteSize, 3);
    expect(look.logo?.share, 0.24);
    expect(look.encodeOptions.minVersion, 6);
  });

  test('scannable looks are inside the envelope with an ok verdict', () {
    for (var s = 0; s < 20; s++) {
      final look = 'https://example.com/$s'.randomLook(seed: s);
      expect(look.inside, isTrue, reason: '$s');
      expect(look.report.verdict, QrScanVerdict.ok, reason: '$s');
      expect(look.colors.inverted, isFalse);
      final code = QrEncoder(options: look.encodeOptions)
          .encode('https://example.com/$s');
      final g = QrRenderer(style: look.style).geometry(code);
      expect(
        const QrVerifier().verifyText(g, 'https://example.com/$s').matches,
        isTrue,
      );
    }
  });
}
