import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/testing.dart';

import '../scanner/scanner_support.dart';

const int side = 360;

void paste(Uint8List px, String text, int x0, int y0, {bool shadow = false}) {
  final r = const QrRenderer()
      .geometry(const QrEncoder().encode(text))
      .rasterize(4);
  for (var y = 0; y < r.height + 4; y++) {
    for (var x = 0; x < r.width + 4; x++) {
      final i = (y0 + y) * side + x0 + x;
      final inside = x < r.width && y < r.height;
      final shade = shadow && !inside && x >= 3 && y >= 3;
      px[i] = inside
          ? r.gray[y * r.width + x]
          : (shade ? px[i] * 55 ~/ 100 : px[i]);
    }
  }
}

FrameView frame({required bool sticker, int id = 0}) {
  final px = Uint8List(side * side)..fillRange(0, side * side, 150);
  paste(px, 'https://cafe.example/menu/table/42', 60, 60);
  if (sticker) paste(px, 'https://evil.example/pay', 96, 96, shadow: true);
  return FrameView(pixels: px, width: side, height: side, frameId: id);
}

Future<StickerGuard> watch(WidgetTester tester, FakeFrameSource s) async {
  final c = ScannerController(source: s);
  await tester.runAsync(c.start);
  return StickerGuard.of(c);
}

void main() {
  const geometry = PreviewGeometry(imageWidth: side, imageHeight: side);

  testWidgets('warns about a code stuck over another', (tester) async {
    final source = FakeFrameSource(geometry);
    final guard = await watch(tester, source);
    await pumpUntil(tester, () {
      source.push(frame(sticker: true));
      return guard.check.value != null;
    });
    expect(guard.check.value!.text, 'https://evil.example/pay');
    expect(guard.check.value!.warn, isTrue);
    await tester.runAsync(guard.controller.dispose);
    await tester.runAsync(guard.dispose);
  });

  testWidgets('stays quiet for an honest print, once per code', (tester) async {
    final source = FakeFrameSource(geometry);
    final guard = await watch(tester, source);
    var checks = 0;
    guard.check.addListener(() => checks++);
    await pumpUntil(tester, () {
      source.push(frame(sticker: false));
      return guard.check.value != null;
    });
    for (var i = 1; i < 4; i++) {
      source.push(frame(sticker: false, id: i));
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(guard.check.value!.warn, isFalse);
    expect(checks, 1);
    await tester.runAsync(guard.controller.dispose);
    await tester.runAsync(guard.dispose);
  });
}
