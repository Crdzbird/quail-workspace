import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

const String _far = 'https://example.com/far';
const String _near = 'https://example.com/near';

Set<String?> _texts(Uint8List gray, int width, int height) => decodeFrame(
  FrameView(pixels: gray, width: width, height: height),
  pipeline: QrReadPipeline.stillImage,
).results.map((r) => r.text).toSet();

void main() {
  testWidgets('a nested code draws both codes and each reads', (tester) async {
    await tester.pumpWidget(
      frame(const QuailNestedCode(outer: _far, inner: _near), size: 492),
    );
    final c = (await tester.runAsync(() => captureGray(tester)))!;
    expect(_texts(c.gray, c.width, c.height), contains(_far));
    final code = nestCodes(_far, _near);
    final k = c.width / (code.outer.size + 8);
    final left = ((4 + code.boxStart - 1) * k).round();
    final side = ((code.box + 2) * k).round();
    final crop = Uint8List(side * side);
    for (var y = 0; y < side; y++) {
      crop.setRange(
        y * side,
        (y + 1) * side,
        c.gray,
        (left + y) * c.width + left,
      );
    }
    expect(_texts(crop, side, side), {_near});
  });
}
