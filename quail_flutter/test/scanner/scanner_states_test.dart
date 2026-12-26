import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import 'scanner_support.dart';

const _g = PreviewGeometry(imageWidth: 320, imageHeight: 240);

Future<ScannerController> _show(
  WidgetTester t,
  FakeFrameSource source, {
  bool autoStart = true,
  bool pick = false,
  Widget Function(BuildContext, ScannerState)? builder,
}) async {
  final c = ScannerController(source: source);
  await t.pumpWidget(
    host(
      QuailScanner(
        controller: c,
        autoStart: autoStart,
        stateBuilder: builder,
        onPickImage: pick ? () async => null : null,
      ),
    ),
  );
  await pumpUntil(t, () => c.state.value is! ScannerStarting);
  return c;
}

void main() {
  testWidgets('denied access explains and retries', (t) async {
    final source = FakeFrameSource(
      _g,
      failure: const CameraPermissionDenied(canAsk: false),
    );
    final c = await _show(t, source, pick: true);
    expect(find.textContaining('Turn it on in Settings'), findsOneWidget);
    await t.tap(find.text('Pick an image'));
    source.failure = null;
    await t.tap(find.text('Try again'));
    await pumpUntil(t, () => c.state.value is ScannerRunning);
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, c);
  });

  testWidgets('each failure has its own message', (t) async {
    for (final (failure, text) in [
      (const CameraPermissionDenied(), 'Camera access is needed'),
      (const CameraRestricted(), 'restricted'),
      (const CameraMissing(), 'No camera'),
      (Exception('x'), 'could not start'),
    ]) {
      final c = await _show(t, FakeFrameSource(_g, failure: failure));
      expect(find.textContaining(text), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await disposeWhilePumping(t, c);
    }
  });

  testWidgets('idle, starting and custom state views', (t) async {
    final c = await _show(t, FakeFrameSource(_g), autoStart: false);
    expect(find.text('The camera is off.'), findsOneWidget);
    expect(
      ScannerMessage(
        const ScannerStarting(),
        onRetry: () {},
      ).build(t.element(find.byType(ScannerMessage))),
      isA<Center>(),
    );
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, c);
    final d = await _show(
      t,
      FakeFrameSource(_g, failure: const CameraMissing()),
      builder: (context, state) => const Text('mine'),
    );
    expect(find.text('mine'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, d);
  });
}
