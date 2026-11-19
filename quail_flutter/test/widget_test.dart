import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/background_painter.dart';
import 'package:quail_flutter/src/widget/code_painter.dart';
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
    final painters = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(QuailCode),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((p) => p.painter!)
        .toList();
    expect(painters.map((p) => p.runtimeType), [
      BackgroundPainter,
      CodePainter,
    ]);
    for (final p in painters) {
      expect(p.shouldRepaint(p), isFalse);
    }
    expect(
      find.descendant(
        of: find.byType(QuailCode),
        matching: find.byType(RepaintBoundary),
      ),
      findsNWidgets(2),
    );
    await tester.pumpWidget(build('changed'));
    expect(state.memo.builds, 2);
  });

  testWidgets('shows the error builder when data does not fit', (tester) async {
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: 'x' * 4000,
          buildInBackground: false,
          errorBuilder: (context, error) => Text(
            error is EncodeException ? 'too long' : '?',
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
    expect(find.text('too long'), findsOneWidget);
    await tester.pumpWidget(
      frame(QuailCode(data: 'x' * 4000, buildInBackground: false)),
    );
    expect(find.byType(CustomPaint), findsNothing);
  });
}
