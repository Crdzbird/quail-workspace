import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  testWidgets('the frames on screen read back into the file', (tester) async {
    final data = Uint8List.fromList(List.generate(300, (i) => i * 7 & 255));
    final stream = QrDataStream(data, streamId: 5, blockSize: 64);
    final shown = <int>[];
    await tester.pumpWidget(
      frame(
        QuailDataStream(
          stream: stream,
          framesPerSecond: 10,
          onFrame: shown.add,
        ),
        size: 360,
      ),
    );
    final receiver = QrStreamReceiver();
    Uint8List? file;
    for (var i = 0; file == null && i < 20; i++) {
      final capture = (await tester.runAsync(() => captureGray(tester)))!;
      final read = decodeFrame(
        FrameView(
          pixels: capture.gray,
          width: capture.width,
          height: capture.height,
        ),
      ).results.single;
      expect(read.rawBytes, stream.frame(shown.last).toBytes());
      file = receiver.add(read);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(file, data);
    expect(shown.length, greaterThan(stream.blocks - 1));
    expect(shown, List.generate(shown.length, (i) => i));
    await tester.pumpWidget(const SizedBox());
  });
}
