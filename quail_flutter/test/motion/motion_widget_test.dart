import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/background_painter.dart';
import 'package:quail_flutter/src/widget/code_painter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import '../helpers/capture.dart';
import '../helpers/shaders.dart';

const _motion = QuailMotion(effect: QrModuleEffect.ripple);

T _painter<T>(WidgetTester tester) => tester
    .widgetList<CustomPaint>(find.byType(CustomPaint))
    .map((p) => p.painter)
    .whereType<T>()
    .single;

QuailCodeState _state(WidgetTester tester) =>
    tester.state<QuailCodeState>(find.byType(QuailCode));

void main() {
  testWidgets('ticks repaint only the code layer, never rebuild (R9)', (
    tester,
  ) async {
    await loadTestShaders(tester);
    await tester.pumpWidget(
      frame(const QuailCode(data: 'tick', motion: _motion)),
    );
    final state = _state(tester);
    expect(state.motion.transition, isNotNull);
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(state.memo.builds, 1);
    expect(_painter<BackgroundPainter>(tester).paints, 1);
    expect(_painter<CodePainter>(tester).paints, greaterThan(30));
    await tester.pump(const Duration(seconds: 1));
    expect(state.motion.transition, isNull);
    expect(state.motion.progress, 1);
  });

  testWidgets('the settled frame is the static frame', (tester) async {
    await loadTestShaders(tester);
    await tester.pumpWidget(frame(const QuailCode(data: 'same')));
    final still = await tester.runAsync(() => captureGray(tester));
    await tester.pumpWidget(
      frame(const QuailCode(data: 'other', motion: _motion)),
    );
    await tester.pumpWidget(
      frame(const QuailCode(data: 'same', motion: _motion)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final moving = await tester.runAsync(() => captureGray(tester));
    expect(moving!.gray, isNot(still!.gray));
    await tester.pumpAndSettle();
    final settled = await tester.runAsync(() => captureGray(tester));
    expect(settled!.gray, still.gray);
  });

  testWidgets('reduced motion skips transitions', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: frame(const QuailCode(data: 'calm', motion: _motion)),
      ),
    );
    expect(_state(tester).motion.transition, isNull);
    expect(_state(tester).motion.progress, 1);
  });

  testWidgets('no reveal without revealOnStart; brushes cross-fade', (
    tester,
  ) async {
    Widget build(Color color) => frame(
      QuailCode(
        data: 'brush',
        brushes: QuailBrushes(foreground: SolidBrush(color)),
        motion: const QuailMotion(revealOnStart: false),
      ),
    );
    await tester.pumpWidget(build(const Color(0xFF000000)));
    final state = _state(tester);
    expect(state.motion.transition, isNull);
    await tester.pumpWidget(build(const Color(0xFF000000)));
    expect(state.motion.transition, isNull);
    await tester.pumpWidget(build(const Color(0xFF1A237E)));
    expect(state.motion.transition, isNotNull);
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.motion.progress, inExclusiveRange(0, 1));
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
  });
}
