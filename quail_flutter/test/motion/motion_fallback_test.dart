import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/motion/module_shaders.dart';
import 'package:quail_flutter/src/widget/code_painter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import '../helpers/capture.dart';
import '../helpers/shaders.dart';

double _progress(WidgetTester tester) =>
    tester.state<QuailCodeState>(find.byType(QuailCode)).motion.progress;

void main() {
  testWidgets('a pixel ratio change repaints the code', (tester) async {
    await tester.pumpWidget(frame(const QuailCode(data: 'zoom')));
    final before =
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (w) => w is CustomPaint && w.painter is CodePainter,
                  ),
                )
                .painter!
            as CodePainter;
    tester.view.devicePixelRatio = 1.5;
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(frame(const QuailCode(data: 'zoom')));
    final after =
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (w) => w is CustomPaint && w.painter is CodePainter,
                  ),
                )
                .painter!
            as CodePainter;
    expect(after.devicePixelRatio, 1.5);
    expect(after.shouldRepaint(before), isTrue);
  });

  testWidgets('without the shader the data layer cross-fades', (tester) async {
    resetModuleProgram();
    moduleShaderKey = 'shaders/missing.frag';
    final previous = debugPrint;
    debugPrint = (message, {wrapWidth}) {};
    await tester.runAsync(loadModuleProgram);
    debugPrint = previous;
    expect(moduleProgram, isNull);
    await tester.pumpWidget(
      frame(const QuailCode(data: 'plain', motion: QuailMotion())),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(_progress(tester), inExclusiveRange(0, 1));
    resetModuleProgram();
    await loadTestShaders(tester);
  });
}
