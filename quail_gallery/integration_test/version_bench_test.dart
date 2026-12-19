import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quail/quail.dart';

const _url = 'https://example.com/menu?table=12';

int _median(void Function() run) {
  run();
  final micros = <int>[];
  final total = Stopwatch()..start();
  while (micros.length < 20 || total.elapsedMilliseconds < 300) {
    final watch = Stopwatch()..start();
    run();
    micros.add(watch.elapsedMicroseconds);
  }
  micros.sort();
  return micros[micros.length ~/ 2];
}

FrameView _emptyFrame() {
  final noise = Random(7);
  final pixels = Uint8List(1280 * 720);
  for (var i = 0; i < pixels.length; i++) {
    pixels[i] = 196 + noise.nextInt(9);
  }
  return FrameView(pixels: pixels, width: 1280, height: 720);
}

/// Times the public API on a device. It uses nothing newer than 0.0.15, so
/// the same file runs in an older gallery to compare versions.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('public API timings', (tester) async {
    const dots = QrStyle(
      data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9),
    );
    const rosette = QrStyle(pattern: QrPattern(style: QrPatternStyle.rosette));
    final long = 'abcdefghijklmnopqrstuvwxyz' * 80;
    final code = const QrEncoder().encode(_url);
    final geometry = const QrRenderer(style: dots).geometry(code);
    final empty = _emptyFrame();
    final tasks = <String, void Function()>{
      'encode link': () => const QrEncoder().encode(_url),
      'encode 2,080 letters': () => const QrEncoder().encode(long),
      'geometry dots': () => const QrRenderer(style: dots).geometry(code),
      'geometry rosette': () => const QrRenderer(style: rosette).geometry(code),
      'svg dots': geometry.toSvg,
      'raster dots': () => geometry.rasterize(8),
      'analyze dots': () =>
          const QrAnalyzer(style: dots).analyze(code, geometry: geometry),
      'random look': () => const QrRandomizer().look(_url, seed: 7),
      'empty frame balanced': () => decodeFrame(empty),
      'empty frame styled': () =>
          decodeFrame(empty, pipeline: QrReadPipeline.styled),
    };
    for (final MapEntry(key: name, value: run) in tasks.entries) {
      debugPrint('VERSION_BENCH,$name,${_median(run)}');
    }
  });
}
