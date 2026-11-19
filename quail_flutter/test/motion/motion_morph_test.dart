import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/widget/quail_code_state.dart';

import '../helpers/capture.dart';
import '../helpers/shaders.dart';

const _liquid = QrStyle(
  data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
);

void main() {
  testWidgets('liquid payload morphs keep shared modules and decode', (
    tester,
  ) async {
    await loadTestShaders(tester);
    Widget build(String data) => frame(
      QuailCode(
        data: data,
        style: _liquid,
        motion: const QuailMotion(effect: QrModuleEffect.wave),
      ),
    );
    await tester.pumpWidget(build('https://example.com/one'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(build('https://example.com/two'));
    final state = tester.state<QuailCodeState>(find.byType(QuailCode));
    final states = state.motion.transition!.states;
    expect(states.to.where((s) => s == 128), isNotEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(await decodeCapture(tester), 'https://example.com/two');
  });

  testWidgets('a logo that moves cross-fades between its places', (
    tester,
  ) async {
    await loadTestShaders(tester);
    final png = await tester.runAsync(
      () async => await pngOf(await solidImage(0xFFE91E63)),
    );
    Widget build(String data) => frame(
      QuailCode(
        data: data,
        encodeOptions: const EncodeOptions(ecc: EccLevel.high),
        logo: QuailLogo(
          image: MemoryImage(png!),
          spec: const QrLogo(width: 5, height: 5),
        ),
        motion: const QuailMotion(),
      ),
    );
    await tester.pumpWidget(build('short'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(build('a much longer payload ' * 4));
    final state = tester.state<QuailCodeState>(find.byType(QuailCode));
    final transition = state.motion.transition!;
    expect(transition.from!.logoRect, isNot(transition.to.logoRect));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(await decodeCapture(tester), 'a much longer payload ' * 4);
  });
}
