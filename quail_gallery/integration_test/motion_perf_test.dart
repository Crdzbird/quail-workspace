import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';

const _small = 'https://example.com/quail/perf';

final String _large = 'quail motion benchmark payload ' * 30;

final Map<String, (String, QrStyle, QrModuleEffect)> _cases = {
  'ripple_v3_squares': (_small, const QrStyle(), QrModuleEffect.ripple),
  'wave_v3_dots': (
    _small,
    const QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9)),
    QrModuleEffect.wave,
  ),
  'ripple_v3_liquid_mask': (
    _small,
    const QrStyle(data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5)),
    QrModuleEffect.ripple,
  ),
  'ripple_large_dots': (
    _large,
    const QrStyle(data: ModuleStyle(shape: ModuleShape.circle, scale: 0.9)),
    QrModuleEffect.ripple,
  ),
};

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final MapEntry(key: name, value: (data, style, effect))
      in _cases.entries) {
    testWidgets(name, (tester) async {
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 1200),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox.square(
                dimension: 360,
                child: QuailCode(
                  data: data,
                  style: style,
                  motion: QuailMotion(effect: effect, driver: controller),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await Future<void>.delayed(const Duration(seconds: 1));
      await binding.traceAction(() async {
        for (var i = 0; i < 4; i++) {
          await controller.forward(from: 0);
          await controller.reverse();
        }
      }, reportKey: name);
      controller.dispose();
    });
  }
}
