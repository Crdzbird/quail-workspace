import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

/// A [width] by [height] gray8 frame with a code of [text] at ([x], [y]).
FrameView codeFrame(
  String text, {
  int width = 320,
  int height = 240,
  int x = 40,
  int y = 40,
  int frameId = 0,
}) {
  final px = Uint8List(width * height)..fillRange(0, width * height, 230);
  final r = const QrRenderer()
      .geometry(const QrEncoder().encode(text))
      .rasterize(4);
  for (var row = 0; row < r.height; row++) {
    px.setRange(
      (y + row) * width + x,
      (y + row) * width + x + r.width,
      r.gray,
      row * r.width,
    );
  }
  return FrameView(pixels: px, width: width, height: height, frameId: frameId);
}

/// Pushes [frame] until [done] completes, so a decode is always queued.
Future<T> feed<T>(
  void Function(FrameView frame) push,
  FrameView frame,
  Future<T> done,
) async {
  var finished = false;
  final result = done.whenComplete(() => finished = true);
  while (!finished) {
    push(frame);
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  return await result;
}

/// Pumps with real waits in between until [done] holds.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  int tries = 400,
}) async {
  for (var i = 0; i < tries && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(done(), isTrue, reason: 'condition not reached');
}

/// [child] at 400 by 400 with reduced motion, so nothing animates forever.
Widget host(Widget child, {bool motion = false}) => MediaQuery(
  data: MediaQueryData(disableAnimations: !motion),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: SizedBox(width: 400, height: 400, child: child)),
  ),
);

/// [frame] encoded as PNG through the engine.
Future<Uint8List> pngOf(FrameView frame) async {
  final rgba = Uint8List(frame.width * frame.height * 4);
  for (var i = 0; i < frame.width * frame.height; i++) {
    rgba
      ..fillRange(4 * i, 4 * i + 3, frame.pixels[i])
      ..[4 * i + 3] = 255;
  }
  final buffer = await ui.ImmutableBuffer.fromUint8List(rgba);
  final codec = await ui.ImageDescriptor.raw(
    buffer,
    width: frame.width,
    height: frame.height,
    pixelFormat: ui.PixelFormat.rgba8888,
  ).instantiateCodec();
  final image = (await codec.getNextFrame()).image;
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

/// Disposes [controller] while pumping, since its reader answers in the
/// test's zone.
Future<void> disposeWhilePumping(
  WidgetTester tester,
  ScannerController controller,
) async {
  var done = false;
  final disposed = controller.dispose().whenComplete(() => done = true);
  await pumpUntil(tester, () => done);
  await disposed;
}
