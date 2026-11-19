import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quail/quail.dart';
import 'package:quail/src/reader/bench_frames.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('reader latency on a 1280 x 720 frame', (tester) async {
    final frames = {
      'code': benchFrame('https://example.com/bench'),
      'empty': FrameView(
        pixels: Uint8List(1280 * 720)..fillRange(0, 1280 * 720, 200),
        width: 1280,
        height: 720,
      ),
    };
    const pipelines = {
      'fast': QrReadPipeline.fast,
      'balanced': QrReadPipeline.balanced,
      'thorough': QrReadPipeline.thorough,
    };
    final report = <String, Object>{};
    for (final MapEntry(key: label, value: frame) in frames.entries) {
      for (final MapEntry(key: name, value: pipeline) in pipelines.entries) {
        benchDecode(frame, pipeline, runs: 10);
        final r = benchDecode(frame, pipeline);
        report['$label/$name'] = {
          'p50_us': r.p50,
          'p95_us': r.p95,
          'decoded': r.decoded,
        };
      }
    }
    final reader = await QuailReader.spawn();
    final micros = <int>[];
    for (var i = 0; i < 50; i++) {
      final watch = Stopwatch()..start();
      await reader.decode(frames['code']!);
      micros.add(watch.elapsedMicroseconds);
    }
    await reader.close();
    micros.sort();
    report['code/balanced/worker round trip'] = {
      'p50_us': micros[24],
      'p95_us': micros[47],
    };
    binding.reportData = {'reader': report};
  });
}
