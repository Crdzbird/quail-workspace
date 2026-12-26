import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

import 'helpers/capture.dart';

const _data = 'https://example.com/background';

Future<MemoryImage> _image(WidgetTester tester, int argb) async {
  final png = await tester.runAsync(
    () async => await pngOf(await solidImage(argb)),
  );
  return MemoryImage(png!);
}

Future<void> _settle(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 20 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  testWidgets('a dark image background gets a veil and still decodes', (
    tester,
  ) async {
    QrContrastReport? report;
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          background: QuailBackground(
            image: await _image(tester, 0xFF202020),
            cornerRadius: 2,
          ),
          contrast: QrContrastGuard(onReport: (r) => report = r),
        ),
      ),
    );
    await _settle(tester, () => report != null);
    expect(report!.veil, greaterThan(0));
    expect(report!.ok, isTrue);
    expect(await decodeCapture(tester), _data);
  });

  testWidgets('without adjustment the report says it fails', (tester) async {
    QrContrastReport? report;
    final messages = <String?>[];
    final previous = debugPrint;
    debugPrint = (message, {wrapWidth}) => messages.add(message);
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          background: QuailBackground(image: await _image(tester, 0xFF202020)),
          contrast: QrContrastGuard(adjust: false, onReport: (r) => report = r),
        ),
      ),
    );
    await _settle(tester, () => report != null);
    debugPrint = previous;
    expect((report!.ok, report!.veil), (false, 0.0));
    expect(messages.join(), contains('contrast ratio'));
  });

  testWidgets('weak brush contrast is reported after the frame', (
    tester,
  ) async {
    QrContrastReport? report;
    final previous = debugPrint;
    debugPrint = (message, {wrapWidth}) {};
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          brushes: const QuailBrushes(
            foreground: SolidBrush(Color(0xFFAAAAAA)),
          ),
          contrast: QrContrastGuard(onReport: (r) => report = r),
        ),
      ),
    );
    await tester.pump();
    debugPrint = previous;
    expect(report!.ok, isFalse);
  });
}
