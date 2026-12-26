import 'dart:ui' as ui;

import 'package:quail/quail.dart';
import 'package:quail_flutter/src/scene/quail_scene.dart';
import 'package:quail_flutter/src/scene/run_off.dart';
import 'package:quail_flutter/src/widget/quail_background.dart';
import 'package:quail_flutter/src/widget/quail_brushes.dart';
import 'package:quail_flutter/src/widget/quail_painter.dart';

bool _same(List<int> a, List<int> b) =>
    a.length == b.length &&
    Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);

Future<ui.Image> _paint(
  QuailScene scene,
  QuailPainter painter,
  double width,
  ui.Color page,
) {
  final height = width * scene.height / scene.width;
  final margin = width / 10;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)
    ..drawPaint(ui.Paint()..color = page)
    ..translate(margin, margin);
  painter.paint(canvas, ui.Size(width, height));
  return recorder.endRecording().toImage(
    (width + 2 * margin).ceil(),
    (height + 2 * margin).ceil(),
  );
}

/// The round-trip verifier on what Flutter paints (R6, ADR 0022): paints
/// [scene] as `QuailCode` does, [width] pixels wide on a [page] margin,
/// with its colours, gradients, images and logo, decodes it with the quail
/// reader on another isolate and compares the payload with [expected].
/// Never logs the payload.
Future<QrVerification> verifyScene(
  QuailScene scene,
  List<int> expected, {
  double width = 400,
  QuailBrushes brushes = const QuailBrushes(),
  QuailBackground background = const QuailBackground(),
  ui.Image? backgroundImage,
  ui.Image? logoImage,
  ui.Color page = const ui.Color(0xFFFFFFFF),
  bool secondChance = false,
}) async {
  final watch = Stopwatch()..start();
  final painter = QuailPainter(
    scene: scene,
    brushes: brushes,
    background: background,
    backgroundImage: backgroundImage,
    logoImage: logoImage,
  );
  final image = await _paint(scene, painter, width, page);
  final data = await image.toByteData();
  final frame = FrameView(
    pixels: data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    width: image.width,
    height: image.height,
    format: QrPixelFormat.rgba8888,
  );
  image.dispose();
  final scan = await runOff(
    () => decodeFrame(
      frame,
      pipeline: QrReadPipeline([QrReadOptions(secondChance: secondChance)]),
    ),
  );
  final hits = [
    for (final r in scan.results)
      if (r.isValid) r,
  ];
  return QrVerification(
    matches: hits.isNotEmpty && _same(hits.first.rawBytes, expected),
    elapsed: watch.elapsed,
    result: hits.isEmpty ? null : hits.first,
  );
}
