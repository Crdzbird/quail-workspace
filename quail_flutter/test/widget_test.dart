import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import 'helpers/capture.dart';

void main() {
  testWidgets('labels the code for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(frame(const QuailCode(data: 'hello')));
    expect(find.bySemanticsLabel('QR code: hello'), findsOneWidget);
    await tester.pumpWidget(
      frame(const QuailCode(data: 'secret', hideDataFromSemantics: true)),
    );
    expect(find.bySemanticsLabel('QR code'), findsOneWidget);
    await tester.pumpWidget(
      frame(const QuailCode(data: 'x', semanticsLabel: 'Pay here')),
    );
    expect(find.bySemanticsLabel('Pay here'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('rebuilding with equal inputs reuses the scene (R9)', (
    tester,
  ) async {
    Widget build(String data) => frame(
      QuailCode(
        data: data,
        style: QrStyle(data: ModuleStyle(shape: ModuleShape.values[5])),
      ),
    );
    await tester.pumpWidget(build('cache'));
    final state = tester.state<QuailCodeState>(find.byType(QuailCode));
    for (var i = 0; i < 30; i++) {
      await tester.pumpWidget(build('cache'));
    }
    expect(state.memo.builds, 1);
    final painter =
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byType(QuailCode),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as QuailPainter;
    expect(painter.shouldRepaint(painter), isFalse);
    expect(
      find.descendant(
        of: find.byType(QuailCode),
        matching: find.byType(RepaintBoundary),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(build('changed'));
    expect(state.memo.builds, 2);
  });

  testWidgets('shows the error builder when data does not fit', (tester) async {
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: 'x' * 4000,
          errorBuilder: (context, error) => Text(
            error is EncodeException ? 'too long' : '?',
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
    expect(find.text('too long'), findsOneWidget);
    await tester.pumpWidget(frame(QuailCode(data: 'x' * 4000)));
    expect(find.byType(CustomPaint), findsNothing);
  });

  testWidgets('paints the logo inside its rect', (tester) async {
    final png = await tester.runAsync(
      () async => await pngOf(await solidImage(0xFF00FF00)),
    );
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: 'logo pixels',
          encodeOptions: const EncodeOptions(ecc: EccLevel.high),
          logo: QuailLogo(
            image: MemoryImage(png!),
            spec: const QrLogo(width: 5, height: 5),
          ),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    final capture = await tester.runAsync(() => captureGray(tester));
    final c = capture!;
    final centre = c.gray[(c.height ~/ 2) * c.width + c.width ~/ 2];
    expect(centre, inInclusiveRange(140, 170));
  });
}
