import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/scene/scene_builder.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import 'helpers/capture.dart';

final String _large = 'b' * backgroundBuildBytes;

QuailCodeState _state(WidgetTester tester) =>
    tester.state<QuailCodeState>(find.byType(QuailCode));

Future<void> _finish(WidgetTester tester) async {
  for (var i = 0; i < 500 && _state(tester).memo.building > 0; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(_state(tester).memo.building, 0);
  await tester.pump();
}

void main() {
  test('a background build matches a direct build', () async {
    final direct = buildScene(data: _large);
    final background = await buildSceneInBackground(data: _large);
    expect(background.code.modules, direct.code.modules);
    expect(background.layers.length, direct.layers.length);
    expect(background.gridOrigin, direct.gridOrigin);
  });

  testWidgets('large payloads build off the UI isolate', (tester) async {
    await tester.pumpWidget(frame(QuailCode(data: _large)));
    expect(_state(tester).memo.scene, isNull);
    expect(find.byType(CustomPaint), findsNothing);
    await _finish(tester);
    expect(await decodeCapture(tester), _large);
    final first = _state(tester).memo.scene;
    final next = 'c' * backgroundBuildBytes;
    await tester.pumpWidget(
      frame(QuailCode(data: next, motion: const QuailMotion())),
    );
    expect(_state(tester).memo.scene, same(first));
    await _finish(tester);
    expect(_state(tester).motion.transition, isNotNull);
    await tester.pumpAndSettle();
    expect(await decodeCapture(tester), next);
  });

  testWidgets('a newer payload wins over a stale background build', (
    tester,
  ) async {
    await tester.pumpWidget(frame(QuailCode(data: _large)));
    await tester.pumpWidget(frame(const QuailCode(data: 'small')));
    await _finish(tester);
    expect(await decodeCapture(tester), 'small');
  });

  testWidgets('background errors reach the error builder', (tester) async {
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: 'x' * 4000,
          errorBuilder: (context, error) => Text(
            error is EncodeException ? 'too long' : '$error',
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );
    expect(find.text('too long'), findsNothing);
    await _finish(tester);
    expect(find.text('too long'), findsOneWidget);
    await tester.pumpWidget(frame(QuailCode(data: 'y' * 4000)));
    await tester.pumpWidget(frame(const QuailCode(data: 'fine again')));
    await _finish(tester);
    expect(_state(tester).memo.error, isNull);
    expect(_state(tester).memo.pending, isNotNull);
  });
}
