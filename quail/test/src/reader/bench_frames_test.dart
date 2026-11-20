import 'package:quail/quail.dart';
import 'package:quail/src/reader/bench_frames.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Future<void> main() async {
  await useCore();
  test('the benchmark frame holds one readable code', () {
    final frame = benchFrame('bench');
    expect((frame.width, frame.height), (1280, 720));
    final result = benchDecode(frame, QrReadPipeline.fast, runs: 3);
    expect(result.decoded, 1);
    expect(result.p95, greaterThanOrEqualTo(result.p50));
  });
}
