import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

void main() {
  setUpAll(useCore);

  test('a default build reads the QR family only', () {
    expect(compiledFormats(), {
      QrFormat.qrCode,
      QrFormat.microQrCode,
      QrFormat.rmqrCode,
    });
  });

  test('pipelines can ask for other formats', () {
    final p = QrReadPipeline.balanced.withFormats({
      QrFormat.qrCode,
      QrFormat.dataMatrix,
    });
    expect(p.passes.map((o) => o.formats).toSet(), {
      {QrFormat.qrCode, QrFormat.dataMatrix},
    });
    expect(p.budget, QrReadPipeline.balanced.budget);
    expect(p.measureQuality, isTrue);
    expect(
      () => decodeFrame(
        FrameView(pixels: Uint8List(64), width: 8, height: 8),
        pipeline: p,
      ),
      throwsA(isA<QuailException>().having((e) => e.status, 'status', 10)),
    );
  });
}
