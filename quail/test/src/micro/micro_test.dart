import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

QrReadResult? _read(QrMicroCode code) {
  final r = code.rasterize(6);
  return decodeFrame(
    FrameView(pixels: r.gray, width: r.side, height: r.side),
    pipeline: QrReadPipeline.stillImage.withFormats({QrFormat.microQrCode}),
  ).results.firstOrNull;
}

void main() {
  setUpAll(useCore);

  final cases = <(String, EccLevel?, int)>[
    ('123', null, 1),
    ('12345', null, 2),
    ('01234567', EccLevel.low, 2),
    ('AC-42', null, 2),
    ('12345678', EccLevel.medium, 2),
    ('quail', null, 3),
    ('HELLO WORLD', EccLevel.medium, 4),
    ('q.example/a', null, 4),
    ('0123456789012345678901234567890', EccLevel.low, 4),
    ('MICRO QR', EccLevel.quartile, 4),
  ];
  for (final (text, ecc, version) in cases) {
    test('"$text" encodes as M$version and reads back', () {
      final code = encodeMicro(text, ecc: ecc);
      expect(code.version, version);
      expect(code.size, 2 * version + 9);
      final read = _read(code);
      expect(read?.text, text);
      expect(read?.info.format, QrFormat.microQrCode);
    });
  }

  test('Latin-1 bytes survive', () {
    final read = _read(encodeMicro('Café'));
    expect(read?.rawBytes, [67, 97, 102, 233]);
  });

  test('Micro QR refuses what it cannot hold', () {
    expect(() => encodeMicro('x' * 40), throwsA(isA<EncodeException>()));
    expect(() => encodeMicro('東京'), throwsA(isA<EncodeException>()));
    expect(
      compiledFormats(),
      containsAll([QrFormat.microQrCode, QrFormat.rmqrCode]),
    );
  });
}
