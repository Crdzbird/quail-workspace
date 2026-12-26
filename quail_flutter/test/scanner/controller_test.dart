import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import 'scanner_support.dart';

const _geometry = PreviewGeometry(imageWidth: 320, imageHeight: 240);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads pushed frames into frames, events and hints', () async {
    final source = FakeFrameSource(_geometry);
    final c = ScannerController(source: source)
      ..bindLifecycle()
      ..setPipeline(QrReadPipeline.styled)
      ..setPolicy(const QrScanPolicy(lostAfter: 3))
      ..setHintPolicy(const QrHintPolicy());
    await c.start();
    c.setPipeline(QrReadPipeline.balanced);
    expect(c.state.value, isA<ScannerRunning>());
    expect(source.running, isTrue);
    final appeared = c.events
        .firstWhere((e) => e is CodeAppeared)
        .then((e) => e as CodeAppeared);
    final event = await feed(source.push, codeFrame('hello'), appeared);
    expect(event.code.result.text, 'hello');
    expect(c.frame.value?.results.single.text, 'hello');
    expect(c.hints.value, isA<Set<ScanHint>>());
    await c.dispose();
    expect(source.disposed, isTrue);
  });

  test('pauses and resumes, also from the app lifecycle', () async {
    final source = FakeFrameSource(_geometry);
    final c = ScannerController(source: source)..bindLifecycle();
    await c.resume();
    expect(c.state.value, isA<ScannerIdle>());
    await c.start();
    await c.start();
    await c.pause();
    expect(c.state.value, isA<ScannerPaused>());
    expect(source.running, isFalse);
    await c.pause();
    await c.resume();
    expect(c.state.value, isA<ScannerRunning>());
    c.didChangeAppLifecycleState(AppLifecycleState.hidden);
    await c.stop();
    expect(c.state.value, isA<ScannerIdle>());
    await c.start();
    c.didChangeAppLifecycleState(AppLifecycleState.inactive);
    await c.freeze();
    expect(c.state.value, isA<ScannerPaused>());
    c.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await c.unfreeze();
    expect(c.state.value, isA<ScannerRunning>());
    await c.dispose();
  });

  test('failures from start become ScannerFailed', () async {
    final denied = FakeFrameSource(
      _geometry,
      failure: const CameraPermissionDenied(canAsk: false),
    );
    final a = ScannerController(source: denied);
    await a.start();
    final state = a.state.value as ScannerFailed;
    expect((state.failure as CameraPermissionDenied).canAsk, isFalse);
    await a.dispose();
    final broken = FakeFrameSource(_geometry, failure: Exception('boom'));
    final b = ScannerController(source: broken);
    await b.start();
    final failure = (b.state.value as ScannerFailed).failure as SourceFailed;
    expect(failure.toString(), contains('boom'));
    await b.dispose();
  });
}
