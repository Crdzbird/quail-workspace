import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'reader_support.dart';

Future<void> main() async {
  await useCore();
  final blank = FrameView(
    pixels: Uint8List(100 * 100)..fillRange(0, 10000, 255),
    width: 100,
    height: 100,
  );

  test('blank frames find nothing; each preset runs its passes', () {
    final scan = decodeFrame(blank, pipeline: QrReadPipeline.stillImage);
    expect(scan.results, isEmpty);
    expect(scan.detected, isFalse);
    expect(scan.passes, 3);
    expect(decodeFrame(blank).passes, 2);
    expect(decodeFrame(blank, pipeline: QrReadPipeline.styled).passes, 2);
    expect(decodeFrame(blank, pipeline: QrReadPipeline.fast).passes, 1);
  });

  test('escalating on detection stops when nothing was seen', () {
    const gated = QrReadPipeline([
      QrReadOptions(tryHarder: false, tryInvert: false),
      QrReadOptions(),
    ], escalateOnDetection: true);
    expect(decodeFrame(blank, pipeline: gated).passes, 1);
  });

  test('balanced reads an inverted code the cheap pass cannot see', () {
    final frame = renderFrame('inverted');
    final inverted = FrameView(
      pixels: Uint8List.fromList([for (final p in frame.pixels) 255 - p]),
      width: frame.width,
      height: frame.height,
    );
    expect(
      decodeFrame(inverted, pipeline: QrReadPipeline.fast).results,
      isEmpty,
    );
    final scan = decodeFrame(inverted);
    expect(scan.results.single.text, 'inverted');
    expect(scan.passes, 2);
  });
}
