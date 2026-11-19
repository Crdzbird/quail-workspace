import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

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
          background: QrBackground(
            image: await _image(tester, 0xFF202020),
            cornerRadius: 2,
          ),
          onContrastReport: (r) => report = r,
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
          adjustContrast: false,
          background: QrBackground(image: await _image(tester, 0xFF202020)),
          onContrastReport: (r) => report = r,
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
          onContrastReport: (r) => report = r,
        ),
      ),
    );
    await tester.pump();
    debugPrint = previous;
    expect(report!.ok, isFalse);
  });

  testWidgets('shader foregrounds skip the image measurement', (tester) async {
    QrContrastReport? report;
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          brushes: QuailBrushes(
            foreground: ShaderBrush(
              (b) => const LinearGradient(
                colors: [Color(0xFF000000), Color(0xFF000044)],
              ).createShader(b),
            ),
          ),
          background: QrBackground(image: await _image(tester, 0xFFEEEEEE)),
          onContrastReport: (r) => report = r,
        ),
      ),
    );
    await _settle(tester, () => false);
    expect(report, isNull);
    expect(
      tester.state<QuailCodeState>(find.byType(QuailCode)).contrast,
      isNotNull,
    );
    expect(kDebugMode, isTrue);
  });

  testWidgets('gradient foregrounds use their lightest colour', (tester) async {
    QrContrastReport? report;
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: _data,
          brushes: const QuailBrushes(
            foreground: LinearGradientBrush(
              colors: [Color(0xFF000000), Color(0xFF303060)],
            ),
          ),
          background: QrBackground(image: await _image(tester, 0xFFF0F0F0)),
          onContrastReport: (r) => report = r,
        ),
      ),
    );
    await _settle(tester, () => report != null);
    expect(report!.ok, isTrue);
    expect(report!.ratio, lessThan(21));
  });
}
