import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'corpus.dart';

const String _link = 'HTTPS://Q.EXAMPLE/';

String _read(QrCode code) {
  final raster = const QrRenderer().geometry(code).rasterize(4);
  return decodeFrame(
    FrameView(
      pixels: Uint8List.fromList(raster.gray),
      width: raster.width,
      height: raster.height,
    ),
    pipeline: QrReadPipeline.thorough,
  ).results.single.text!;
}

void main() {
  setUpAll(useCore);

  test('compressed codes render, read back and expand', () {
    for (final text in compressCorpus) {
      final c = compressCode(text, link: _link);
      final read = _read(c.after);
      expect(read, c.payload);
      expect(expandPayload(read), text);
    }
  });

  test('the corpus saves the versions the ADR reports', () {
    final results = [
      for (final t in compressCorpus) compressCode(t, link: _link),
    ];
    expect(
      [for (final c in results) (c.before.version, c.after.version)],
      [
        (5, 4),
        (5, 4),
        (5, 3),
        (8, 5),
        (8, 5),
        (10, 6),
        (11, 7),
        (4, 4),
        (4, 4),
        (8, 6),
        (8, 6),
      ],
    );
    expect(results.where((c) => c.smaller), hasLength(9));
    expect(compressCode(compressCorpus[5], link: '').after.version, 5);
  });

  test('read content shows up as what was compressed', () {
    final registry = ContentRegistry.standard();
    QrContent parse(int i) => registry.parse(
      _read(compressCode(compressCorpus[i], link: _link).after),
    );
    final contact = parse(5) as ContactContent;
    expect((contact.name, contact.organization), ('Ada Quail', 'Quail Labs'));
    final wifi = parse(7) as WifiContent;
    expect(
      (wifi.ssid, wifi.password),
      ('Quail Cafe Guest', 'sunflower-seeds-42'),
    );
    expect((parse(0) as UrlContent).uri, Uri.parse(compressCorpus[0]));
    expect((parse(9) as TextContent).text, compressCorpus[9]);
    expect(registry.parse('${_link}QZ1.:::'), isA<UrlContent>());
  });
}
