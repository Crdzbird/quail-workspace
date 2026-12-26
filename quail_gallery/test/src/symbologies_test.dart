import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

const Map<String, QrFormat> _fixtures = {
  'data_matrix': QrFormat.dataMatrix,
  'aztec': QrFormat.aztec,
  'pdf417': QrFormat.pdf417,
};

void main() {
  test('the gallery build reads its extra formats', () {
    expect(
      compiledFormats(),
      containsAll([QrFormat.qrCode, ..._fixtures.values]),
    );
    expect(compiledFormats(), isNot(contains(QrFormat.maxiCode)));
  });

  testWidgets('Data Matrix, Aztec and PDF417 read', (tester) async {
    final pipeline = QrReadPipeline.stillImage.withFormats(compiledFormats());
    final read = await tester.runAsync(() async {
      final found = <QrFormat?, String?>{};
      for (final MapEntry(:key, :value) in _fixtures.entries) {
        final bytes = File('test/fixtures/$key.png').readAsBytesSync();
        final frame = await decodeImageBytes(bytes);
        final result = decodeFrame(frame, pipeline: pipeline).results.single;
        found[result.info.format] = result.text;
        expect(result.info.format, value);
      }
      return found;
    });
    expect(read, {
      QrFormat.dataMatrix: 'quail reads DataMatrix too',
      QrFormat.aztec: 'quail reads Aztec too',
      QrFormat.pdf417: 'quail reads PDF417 too',
    });
  });
}
