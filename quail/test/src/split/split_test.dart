import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

QrReadResult _read(QrCode code) {
  final raster = const QrRenderer().geometry(code).rasterize(4);
  return decodeFrame(
    FrameView(
      pixels: Uint8List.fromList(raster.gray),
      width: raster.width,
      height: raster.height,
    ),
    pipeline: QrReadPipeline.thorough,
  ).results.single;
}

void main() {
  setUpAll(useCore);

  final text = List.generate(
    60,
    (i) => 'Línea $i: café, niño, crème brûlée, 東京 $i.',
  ).join('\n');

  test('a long text splits, reads and joins back', () {
    final codes = splitCodes(text, maxVersion: 12);
    expect(codes.length, inInclusiveRange(2, 16));
    expect(codes.map((c) => c.version).toSet(), hasLength(1));
    final results = codes.map(_read).toList();
    final infos = results.map((r) => r.info.structuredAppend!).toList();
    expect(infos.map((i) => i.index), List.generate(codes.length, (i) => i));
    expect(infos.map((i) => i.count).toSet(), {codes.length});
    final assembler = QrSplitAssembler();
    final order = [...results.reversed, results.first];
    final whole = [for (final r in order) assembler.add(r)].whereType<String>();
    expect(whole.first, text);
    expect(assembler.progress.values.single, (codes.length, codes.length));
  });

  test('ASCII needs no ECI and plain codes are ignored', () {
    final codes = splitCodes('A' * 900, ecc: EccLevel.high, maxVersion: 10);
    expect(codes.length, greaterThan(1));
    final assembler = QrSplitAssembler();
    String? whole;
    for (final c in codes) {
      whole = assembler.add(_read(c)) ?? whole;
    }
    expect(whole, 'A' * 900);
    expect(assembler.add(_read(const QrEncoder().encode('plain'))), isNull);
  });

  test('more than 16 codes is refused', () {
    expect(() => splitCodes('x' * 5000, maxVersion: 2), throwsArgumentError);
  });
}
