import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

Future<Uint8List> _logo(void Function(Canvas c) draw) async {
  final recorder = ui.PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(200, 200);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

void _round(Canvas c) => c
  ..drawCircle(
    const Offset(100, 100),
    95,
    Paint()..color = const Color(0xFFF57C00),
  )
  ..drawCircle(
    const Offset(100, 100),
    40,
    Paint()..color = const Color(0xFF1565C0),
  );

void _square(Canvas c) => c
  ..drawRect(
    const Rect.fromLTWH(0, 0, 200, 200),
    Paint()..color = const Color(0xFF2E7D32),
  )
  ..drawRect(
    const Rect.fromLTWH(0, 70, 200, 60),
    Paint()..color = const Color(0xFFFBC02D),
  );

void _ring(Canvas c) => c.drawCircle(
  const Offset(100, 100),
  80,
  Paint()
    ..color = const Color(0xFF6A1B9A)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 14,
);

void main() {
  for (final (name, draw, shapes) in [
    ('round', _round, 'rounded'),
    ('square', _square, 'connected'),
    ('ring', _ring, 'dots'),
  ]) {
    testWidgets('a $name logo becomes a brand that scans', (tester) async {
      final read = await tester.runAsync(() async {
        final logo = MemoryImage(await _logo(draw));
        final brand = await brandFromLogo(logo);
        final code = brand.code('https://example.com/$name');
        return (brand, await scanImage(await codePng(code, size: 600)));
      });
      final (brand, frame) = read!;
      expect(brand.shapes, shapes);
      final ground = (brand.background.brush as SolidBrush).color;
      for (final c in brand.brushes.foreground.colors) {
        expect(contrastRatio(c, ground), greaterThanOrEqualTo(4.5));
      }
      expect(frame.results.single.text, 'https://example.com/$name');
    });
  }

  testWidgets('the palette follows the logo', (tester) async {
    final brand = (await tester.runAsync(
      () => _logo(_round).then((b) => brandFromLogo(MemoryImage(b))),
    ))!;
    final first = brand.palette.first;
    expect(HSVColor.fromColor(first).hue, closeTo(30, 8));
    expect(
      brand.palette.map((c) => HSVColor.fromColor(c).hue),
      contains(closeTo(210, 8)),
    );
  });
}
