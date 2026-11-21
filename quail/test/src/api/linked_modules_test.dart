import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const _text = 'https://example.com/linked';

QrStyle _style(ModuleShape shape, double scale) => QrStyle(
  data: ModuleStyle(shape: shape, scale: scale),
);

Future<void> main() async {
  await useCore();
  final code = const QrEncoder().encode(_text);

  test('chains fill with the non-zero rule, bars do not', () {
    for (final (shape, nonZero) in [
      (ModuleShape.barsHorizontal, false),
      (ModuleShape.barsVertical, false),
      (ModuleShape.chain, true),
      (ModuleShape.chainFull, true),
    ]) {
      final g = QrRenderer(style: _style(shape, 0.75)).geometry(code);
      final data = g.layers.firstWhere((l) => l.role == LayerRole.data);
      expect(data.nonZero, nonZero, reason: shape.name);
      expect(
        g.layers.where((l) => l.role != LayerRole.data && l.nonZero),
        isEmpty,
      );
      final svg = g.toSvg();
      expect(svg.contains('fill-rule="nonzero"'), nonZero, reason: shape.name);
    }
  });

  test('bars and chains read back through the core rasterizer', () {
    for (final shape in [
      ModuleShape.barsHorizontal,
      ModuleShape.barsVertical,
      ModuleShape.chain,
      ModuleShape.chainFull,
    ]) {
      final g = QrRenderer(style: _style(shape, 0.7)).geometry(code);
      expect(
        const QrVerifier().verifyText(g, _text).matches,
        isTrue,
        reason: shape.name,
      );
    }
  });

  test('the envelope bounds the scale of bars and chains', () {
    const envelope = QrSafeEnvelope();
    for (final (shape, scale, inside) in [
      (ModuleShape.barsHorizontal, 0.5, true),
      (ModuleShape.barsVertical, 0.45, false),
      (ModuleShape.chain, 0.6, true),
      (ModuleShape.chain, 0.8, true),
      (ModuleShape.chainFull, 0.5, false),
      (ModuleShape.chainFull, 0.85, false),
    ]) {
      expect(
        envelope.check(_style(shape, scale)),
        inside ? isEmpty : [QrEnvelopeViolation.dataShape],
        reason: '${shape.name} $scale',
      );
    }
  });
}
