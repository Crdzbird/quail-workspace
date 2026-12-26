import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const double _w = 480;
const double _h = 320;

Future<(ui.Image, QrPlacement)> _poster() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, _w, _h),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(0, _h), [
          const Color(0xFFE3F2FD),
          const Color(0xFFFFF3E0),
        ]),
    );
  final random = Random(3);
  for (var i = 0; i < 260; i++) {
    final x = random.nextDouble() * _w * 0.62;
    final top = _h * (0.25 + random.nextDouble() * 0.4);
    canvas.drawRect(
      Rect.fromLTWH(x, top, 8 + random.nextDouble() * 22, _h - top),
      Paint()..color = Color(0xFF000000 | random.nextInt(0xFFFFFF)),
    );
  }
  final image = await recorder.endRecording().toImage(_w.toInt(), _h.toInt());
  final data = await image.toByteData();
  final frame = FrameView(
    pixels: data!.buffer.asUint8List(),
    width: image.width,
    height: image.height,
    format: QrPixelFormat.rgba8888,
  );
  return (image, placeCode(frame, modules: 33));
}

/// A drawn poster and the code placed on its calmest, brightest part.
Widget placementDemo() => FutureBuilder<(ui.Image, QrPlacement)>(
  future: _poster(),
  builder: (_, s) => switch (s.data) {
    (final image, final p)? => SizedBox(
      width: _w,
      height: _h + 24,
      child: Stack(
        children: [
          RawImage(image: image, width: _w, height: _h),
          Positioned(
            left: p.left,
            top: p.top,
            width: p.side,
            height: p.side,
            child: const QuailCode(data: 'https://example.com/poster'),
          ),
          Positioned(
            left: 0,
            top: _h + 4,
            child: Text(
              'busyness ${p.busyness.toStringAsFixed(3)}, '
              'brightness ${p.brightness.toStringAsFixed(2)}, '
              '${p.needsPlate ? 'needs a plate' : 'no plate needed'}',
            ),
          ),
        ],
      ),
    ),
    null => const SizedBox(width: _w, height: _h + 24),
  },
);
