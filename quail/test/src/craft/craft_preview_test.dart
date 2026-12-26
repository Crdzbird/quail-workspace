import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const List<String> _texts = [
  'https://example.com/craft',
  'https://pub.dev/packages/quail?craft=lego-plates-and-stitches',
];

String? _read(QrRaster r, QrReadPipeline pipeline) => decodeFrame(
  FrameView(pixels: r.gray, width: r.width, height: r.height),
  pipeline: pipeline,
).results.where((r) => r.isValid).firstOrNull?.text;

void main() {
  setUpAll(useCore);

  for (final text in _texts) {
    test('every plan of "$text" reads as built', () {
      final code = const QrEncoder().encode(text);
      for (final scale in [6, 10, 16]) {
        final views = [
          brickPreview(brickPlan(code), pixelsPerStud: scale),
          stitchPreview(stitchChart(code), pixelsPerCell: scale),
          blockPreview(code, pixelsPerBlock: scale),
        ];
        for (final v in views) {
          expect(_read(v, QrReadPipeline.styled), text, reason: '$scale');
        }
      }
      final far = stitchPreview(stitchChart(code), pixelsPerCell: 6);
      expect(_read(far, QrReadPipeline.balanced), text);
      final near = stitchPreview(stitchChart(code), pixelsPerCell: 12);
      expect(_read(near, QrReadPipeline.balanced), isNull);
    });
  }
}
