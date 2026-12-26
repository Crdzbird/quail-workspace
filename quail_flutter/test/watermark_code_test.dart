import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  testWidgets('the painted watermark reads back with the code', (tester) async {
    const text = 'https://example.com/watermark/0045';
    final code = const QrEncoder(
      options: EncodeOptions(minVersion: 5, maxVersion: 5),
    ).encode(text);
    final mark = watermarkCode(code, utf8.encode('quail'));
    await tester.pumpWidget(
      frame(QuailWatermarkCode(watermark: mark), size: 450),
    );
    final capture = (await tester.runAsync(() => captureGray(tester)))!;
    final photo = FrameView(
      pixels: capture.gray,
      width: capture.width,
      height: capture.height,
    );
    expect(utf8.decode(readWatermark(photo)!), 'quail');
    expect(await decodeCapture(tester), text);
  });
}
