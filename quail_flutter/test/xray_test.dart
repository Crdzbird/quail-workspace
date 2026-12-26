import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/xray/xray_painter.dart';

import 'helpers/capture.dart';

QrCode _code() => const QrEncoder(
  options: EncodeOptions(minVersion: 7, maxVersion: 7, boostEcc: false),
).encode('https://example.com/x-ray');

void main() {
  testWidgets('the X-ray paints every part and its legend counts', (
    tester,
  ) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: SizedBox(
            width: 400,
            child: QuailXray(code: _code(), showMask: true),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('finder 147'), findsOneWidget);
    expect(find.text('version 36'), findsOneWidget);
    expect(find.text('format 30'), findsOneWidget);
    expect(
      find.textContaining('124 data and 72 error correction codewords'),
      findsOneWidget,
    );
  });

  testWidgets('the X-ray picture itself still reads as the code', (
    tester,
  ) async {
    final xray = QrXray.of(_code());
    await tester.pumpWidget(
      frame(
        ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: CustomPaint(
              painter: XrayPainter(xray, showOrder: false),
              size: const Size.square(330),
            ),
          ),
        ),
        size: 410,
      ),
    );
    expect(await decodeCapture(tester), 'https://example.com/x-ray');
  });
}
