import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

FrameView _styled(QrStyle style, String text) {
  final code = const QrEncoder().encode(text);
  final r = QrRenderer(style: style).geometry(code).rasterize(4);
  return FrameView(pixels: r.gray, width: r.width, height: r.height);
}

Future<void> main() async {
  await useCore();
  const dottedEyes = QrStyle(
    data: ModuleStyle(shape: ModuleShape.circle, scale: 0.8),
    finderFrame: EyeStyle(shape: EyeShape.asData),
    finderBall: EyeStyle(shape: EyeShape.asData),
  );
  final long = 'LONG PAYLOAD FOR VERSION SPREAD 0123456789 abcdef ${'q' * 380}';

  test('the second chance reads eyes the primary decoder misses', () {
    final frame = _styled(dottedEyes, long);
    final primary = decodeFrame(
      frame,
      pipeline: const QrReadPipeline([QrReadOptions(secondChance: false)]),
    );
    final scan = decodeFrame(frame, pipeline: QrReadPipeline.thorough);
    expect(primary.results, isEmpty);
    expect(scan.results.single.text, long);
    expect(scan.results.single.info.secondChance, isTrue);
    expect(scan.results.single.corners, hasLength(4));
  });

  test('a style hint is accepted and quality is measured', () {
    final frame = _styled(const QrStyle(), 'hinted');
    final code = const QrEncoder().encode('hinted');
    final hint = QrReadPipeline([
      QrReadOptions(hiddenModules: Uint8List(code.size * code.size)),
    ]);
    expect(decodeFrame(frame, pipeline: hint).results.single.text, 'hinted');
    final q = measureFrame(frame);
    expect(q.contrast, greaterThan(200));
    expect(q.sharpness, greaterThan(0.05));
    expect(q.glare, greaterThan(0));
    expect(q.brightness, greaterThan(100));
  });
}
