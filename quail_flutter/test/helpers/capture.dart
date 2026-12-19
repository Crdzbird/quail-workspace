import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail/quail.dart';

/// Wraps [child] in a fixed-size, directional box with a key to capture.
Widget frame(Widget child, {double size = 300}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: RepaintBoundary(
      key: const Key('capture'),
      child: SizedBox(width: size, height: size, child: child),
    ),
  ),
);

/// Captures the keyed boundary as RGBA and converts it to gray8.
Future<({Uint8List gray, int width, int height})> captureGray(
  WidgetTester tester,
) async {
  final boundary = tester.renderObject(
    find.byKey(const Key('capture')),
  ) as RenderRepaintBoundary;
  final image = await boundary.toImage();
  final data = (await image.toByteData())!;
  final rgba = data.buffer.asUint8List();
  final gray = Uint8List(image.width * image.height);
  for (var i = 0; i < gray.length; i++) {
    gray[i] =
        (rgba[4 * i] * 299 + rgba[4 * i + 1] * 587 + rgba[4 * i + 2] * 114) ~/
        1000;
  }
  return (gray: gray, width: image.width, height: image.height);
}

/// Renders the keyed boundary and decodes it with the core's reader.
Future<String?> decodeCapture(WidgetTester tester) async {
  final capture = await tester.runAsync(() => captureGray(tester));
  final scan = decodeFrame(
    FrameView(
      pixels: capture!.gray,
      width: capture.width,
      height: capture.height,
    ),
  );
  return scan.results.where((r) => r.isValid).firstOrNull?.text;
}

/// A decoded solid-colour test image for logos and backgrounds.
Future<ui.Image> solidImage(int argb, {int size = 64}) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawRect(
    ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
    ui.Paint()..color = ui.Color(argb),
  );
  return await recorder.endRecording().toImage(size, size);
}

/// PNG bytes of [image].
Future<Uint8List> pngOf(ui.Image image) async =>
    (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer
        .asUint8List();
