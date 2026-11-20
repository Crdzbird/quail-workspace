import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import 'scanner_support.dart';

const _g = PreviewGeometry(imageWidth: 320, imageHeight: 240);

void main() {
  testWidgets('reads a code, gives feedback and announces it', (t) async {
    final semantics = t.ensureSemantics();
    final calls = <MethodCall>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async => calls.add(call),
    );
    final source = FakeFrameSource(
      _g,
      preview: const ColoredBox(color: Color(0xFF808080), key: Key('p')),
    );
    final c = ScannerController(source: source);
    TrackedCode? found;
    var sounds = 0;
    await t.pumpWidget(
      host(
        QuailScanner(
          controller: c,
          window: ScanWindow.full,
          feedback: ScannerFeedback(
            onSound: () => sounds++,
            freezeOnResult: true,
          ),
          onDetect: (code) => found = code,
        ),
      ),
    );
    await pumpUntil(t, () => c.state.value is ScannerRunning);
    expect(find.byKey(const Key('p')), findsOneWidget);
    await pumpUntil(t, () {
      source.push(codeFrame('scan me'));
      return found != null;
    });
    expect(found!.result.text, 'scan me');
    expect(sounds, 1);
    expect(source.frozen, isTrue);
    expect(calls.any((m) => m.method == 'HapticFeedback.vibrate'), isTrue);
    await t.pump();
    expect(find.bySemanticsLabel('scan me'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, c);
    semantics.dispose();
  });

  testWidgets('controls act on the source and pick images', (t) async {
    final semantics = t.ensureSemantics();
    final source = FakeFrameSource(_g);
    final c = ScannerController(source: source);
    final png = (await t.runAsync(() => pngOf(codeFrame('picked'))))!;
    String? found;
    await t.pumpWidget(
      host(
        QuailScanner(
          controller: c,
          onPickImage: () async => png,
          onDetect: (code) => found = code.result.text,
        ),
        motion: true,
      ),
    );
    await pumpUntil(t, () => c.state.value is ScannerRunning);
    await t.tap(find.bySemanticsLabel('Torch on'));
    await pumpUntil(t, () => source.torchOn);
    await t.tap(find.bySemanticsLabel('Switch camera'));
    await pumpUntil(t, () => source.lens.id == 'front');
    await t.tapAt(
      t.getTopRight(find.bySemanticsLabel('Zoom')) - const Offset(2, -10),
    );
    await pumpUntil(t, () => source.zoom > 3.5);
    await t.tapAt(const Offset(400, 300));
    await pumpUntil(t, () => source.focused.isNotEmpty);
    expect(source.focused.single.$1, closeTo(0.5, 0.01));
    await t.tap(find.bySemanticsLabel('Pick an image'));
    await pumpUntil(t, () => found == 'picked');
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, c);
    semantics.dispose();
  });
}
