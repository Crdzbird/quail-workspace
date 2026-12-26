import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  testWidgets('the painted layers read back, the first also in grey', (
    tester,
  ) async {
    const texts = ['https://example.com/one', 'chroma two', 'chroma three'];
    final layers = colorLayers(texts[0], texts[1], texts[2]);
    await tester.pumpWidget(frame(QuailColorLayers(layers: layers), size: 330));
    final rgba = await tester.runAsync(() async {
      final boundary = tester.renderObject(
        find.byKey(const Key('capture')),
      ) as RenderRepaintBoundary;
      final image = await boundary.toImage();
      return (
        (await image.toByteData())!.buffer.asUint8List(),
        image.width,
        image.height,
      );
    });
    final (pixels, w, h) = rgba!;
    final photo = FrameView(
      pixels: pixels,
      width: w,
      height: h,
      format: QrPixelFormat.rgba8888,
    );
    expect(readColorLayers(photo), texts);
    expect(await decodeCapture(tester), texts.first);
  });
}
