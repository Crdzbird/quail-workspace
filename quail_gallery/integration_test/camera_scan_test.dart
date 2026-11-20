import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_camera/quail_camera.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'camera_stats.dart';

const int _fps = int.fromEnvironment('CAMERA_FPS');
const int _seconds = int.fromEnvironment('SCAN_SECONDS', defaultValue: 10);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('camera through the scanner', (tester) async {
    final source = _fps == 0
        ? CameraFrameSource()
        : CameraFrameSource(fps: _fps);
    final controller = ScannerController(source: source);
    final layouts = <String>{};
    final rotations = <int>{};
    final scans = <QrScanFrame>[];
    final timings = <FrameTiming>[];
    final watch = Stopwatch();
    Duration? firstCode;
    var delivered = 0;
    void onTimings(List<FrameTiming> t) => timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(onTimings);
    final frames = source.frames.listen((f) {
      delivered++;
      layouts.add(
        '${f.width}x${f.height}, row ${f.rowStride}, ${f.format.name}',
      );
    });
    final events = controller.events.listen((e) {
      switch (e) {
        case FrameScanned(:final frame):
          scans.add(frame);
          rotations.add(source.geometry.value?.rotation ?? -1);
        case CodeAppeared():
          firstCode ??= watch.elapsed;
        case CodeUpdated() || CodeLost():
          break;
      }
    });
    watch.start();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: QuailScanner(controller: controller)),
      ),
    );
    final end = DateTime.now().add(const Duration(seconds: _seconds));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    final seconds = watch.elapsed.inMilliseconds / 1000;
    SchedulerBinding.instance.removeTimingsCallback(onTimings);
    await frames.cancel();
    await events.cancel();
    await tester.pumpWidget(const SizedBox());
    await controller.dispose();
    binding.reportData = {
      'camera_scan_fps$_fps': cameraStats(
        state: controller.state.value.runtimeType.toString(),
        seconds: seconds,
        delivered: delivered,
        scans: scans,
        layouts: layouts,
        rotations: rotations,
        timings: timings,
        firstCode: firstCode,
      ),
    };
    expect(delivered, greaterThan(0));
  });
}
