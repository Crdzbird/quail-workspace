import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import '../helpers/capture.dart';
import '../helpers/shaders.dart';

double _progress(WidgetTester tester) =>
    tester.state<QuailCodeState>(find.byType(QuailCode)).motion.progress;

void main() {
  testWidgets('touch and hold force the settled frame', (tester) async {
    await loadTestShaders(tester);
    final hold = ValueNotifier(false);
    final controller = AnimationController(vsync: const TestVSync());
    await tester.pumpWidget(
      frame(
        QuailCode(
          data: 'hold',
          motion: QuailMotion(
            driver: controller,
            curve: Curves.linear,
            pauseOnTouch: true,
            hold: hold,
          ),
        ),
      ),
    );
    controller.value = 0.4;
    await tester.pump();
    expect(_progress(tester), 0.4);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(QuailCode)),
    );
    expect(_progress(tester), 1);
    await gesture.up();
    expect(_progress(tester), 0.4);
    hold.value = true;
    expect(_progress(tester), 1);
    hold.value = false;
    controller.value = 1;
    await tester.pump();
    expect(_progress(tester), 1);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
    hold.dispose();
  });

  testWidgets('holding finishes an implicit transition', (tester) async {
    await tester.pumpWidget(
      frame(
        const QuailCode(data: 'press', motion: QuailMotion(pauseOnTouch: true)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final state = tester.state<QuailCodeState>(find.byType(QuailCode));
    expect(state.motion.transition, isNotNull);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(QuailCode)),
    );
    await gesture.cancel();
    await tester.pump();
    expect(state.motion.transition, isNull);
  });
}
