import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

void main() {
  testWidgets('a Micro QR widget reads back', (tester) async {
    await tester.pumpWidget(
      frame(const QuailMicroCode(data: 'A-42'), size: 200),
    );
    final capture = await tester.runAsync(() => captureGray(tester));
    final read = decodeFrame(
      FrameView(
        pixels: capture!.gray,
        width: capture.width,
        height: capture.height,
      ),
      pipeline: QrReadPipeline.stillImage.withFormats({QrFormat.microQrCode}),
    ).results.firstOrNull?.text;
    expect(read, 'A-42');
  });
}
