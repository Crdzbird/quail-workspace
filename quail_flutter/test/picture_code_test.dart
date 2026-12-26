import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

Future<Uint8List> _photo() async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawRect(
      const Rect.fromLTWH(0, 0, 160, 160),
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, const Offset(160, 160), [
          const Color(0xFFFFFFFF),
          const Color(0xFF202020),
        ]),
    )
    ..drawCircle(
      const Offset(80, 80),
      40,
      Paint()..color = const Color(0xFF000000),
    );
  final image = await recorder.endRecording().toImage(160, 160);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

void main() {
  testWidgets('a picture code draws and reads back', (tester) async {
    final bytes = (await tester.runAsync(_photo))!;
    await tester.pumpWidget(
      frame(
        QuailPictureCode(
          data: 'https://example.com/photo',
          image: MemoryImage(bytes),
        ),
        size: 420,
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
    }
    expect(find.byType(CustomPaint), findsWidgets);
    expect(await decodeCapture(tester), 'https://example.com/photo');
  });
}
