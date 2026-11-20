import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import 'scanner_support.dart';

const _g = PreviewGeometry(imageWidth: 320, imageHeight: 240);

Future<ScannerController> _scan(
  WidgetTester t,
  ScanWindow window, {
  PreviewSource? preview,
}) async {
  final source = preview ?? FakeFrameSource(_g);
  final c = ScannerController(source: source);
  await t.pumpWidget(host(QuailScanner(controller: c, window: window)));
  await pumpUntil(t, () => c.state.value is ScannerRunning);
  return c;
}

Future<int> _read(WidgetTester t, ScannerController c, FrameView f) async {
  final source = c.source as FakeFrameSource;
  var frames = 0;
  await pumpUntil(t, () {
    source.push(f);
    frames += c.frame.value == null ? 0 : 1;
    return frames > 3;
  });
  return c.frame.value!.results.length;
}

void main() {
  testWidgets('the window crops what is read', (t) async {
    final c = await _scan(t, const ScanWindow(extent: 0.6));
    expect(await _read(t, c, codeFrame('edge', x: 4, y: 4)), 0);
    expect(await _read(t, c, codeFrame('middle', x: 102, y: 62)), 1);
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, c);
  });

  testWidgets('an oval window drops codes outside its shape', (t) async {
    final c = await _scan(
      t,
      const ScanWindow(shape: WindowShape.oval, extent: 0.9),
    );
    expect(await _read(t, c, codeFrame('middle', x: 118, y: 78)), 1);
    expect(await _read(t, c, codeFrame('corner', x: 14, y: 4)), 0);
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, c);
  });

  testWidgets('draggable and following windows', (t) async {
    final c = await _scan(
      t,
      const ScanWindow(placement: ScanPlacement.draggable, extent: 0.5),
    );
    final source = c.source as FakeFrameSource;
    await t.dragFrom(const Offset(400, 300), const Offset(60, 10));
    await t.pump();
    final a = await t.startGesture(const Offset(350, 250));
    final b = await t.startGesture(const Offset(450, 250), pointer: 7);
    await t.pump();
    await a.moveTo(const Offset(300, 250));
    await b.moveTo(const Offset(500, 250));
    await t.pump();
    await a.up();
    await b.up();
    await pumpUntil(t, () => source.zoom > 1.2);
    await t.drag(find.bySemanticsLabel('Zoom'), const Offset(-400, 0));
    await pumpUntil(t, () => source.zoom == 1);
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, c);
    final f = await _scan(
      t,
      const ScanWindow(placement: ScanPlacement.followCode),
    );
    expect(await _read(t, f, codeFrame('follow', x: 200, y: 100)), 1);
    await t.pumpWidget(const SizedBox());
    await disposeWhilePumping(t, f);
  });
}
