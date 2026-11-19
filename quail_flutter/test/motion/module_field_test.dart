import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/motion/module_field.dart';
import 'package:quail_flutter/src/motion/sdf_shape.dart';

int _circles(QuailScene scene, QrStyle style, QrLogoSolution? logo) {
  final geometry = QrRenderer(style: style)
      .geometry(scene.code, hidden: logo?.hidden);
  final data = geometry.layers.firstWhere((l) => l.role == LayerRole.data);
  return data.verbs.where((v) => v == PathVerb.move.index).length;
}

int _sum(Uint8List bytes) => bytes.fold(0, (a, b) => a + b);

void main() {
  test('drawn modules match the core geometry, logo and eyes included', () {
    for (final style in [
      const QrStyle(data: ModuleStyle(shape: ModuleShape.circle)),
      const QrStyle(
        data: ModuleStyle(shape: ModuleShape.circle),
        finderFrame: EyeStyle(shape: EyeShape.asData),
        finderBall: EyeStyle(shape: EyeShape.asData),
        alignmentFrame: EyeStyle(shape: EyeShape.asData),
        alignmentBall: EyeStyle(shape: EyeShape.asData),
      ),
    ]) {
      const logo = QrLogo(width: 7, height: 7);
      final scene = buildScene(
        data: 'https://example.com/fields',
        encodeOptions: const EncodeOptions(ecc: EccLevel.high, minVersion: 7),
        style: style,
        logo: logo,
      );
      final solution = solveLogo(scene.code, logo);
      expect(scene.hidden, isNotNull);
      expect(_sum(drawnModules(scene)), _circles(scene, style, solution));
    }
  });

  test('shared modules are pinned in the new code only', () {
    final from = Uint8List.fromList([1, 1, 0, 0]);
    final to = Uint8List.fromList([1, 0, 1, 0]);
    final shared = fieldStates(from, to, share: true);
    expect(shared.from, [0, 255, 0, 0]);
    expect(shared.to, [128, 0, 255, 0]);
    final apart = fieldStates(from, to, share: false);
    expect(apart.from, [255, 255, 0, 0]);
    expect(apart.to, [255, 0, 255, 0]);
    final reveal = fieldStates(null, to, share: true);
    expect(reveal.from, isNull);
    expect(reveal.to, [255, 0, 255, 0]);
    final resized = fieldStates(Uint8List(9), to, share: true);
    expect(resized.to, [255, 0, 255, 0]);
  });

  testWidgets('field images hold one exact pixel per module', (tester) async {
    final states = Uint8List.fromList([255, 0, 128, 0, 255, 128, 0, 0, 255]);
    final red = await tester.runAsync(() async {
      final image = fieldImage(states, 3);
      final bytes = (await image.toByteData())!.buffer.asUint8List();
      image.dispose();
      return [for (var i = 0; i < 9; i++) bytes[4 * i]];
    });
    expect(red, states);
  });

  test('module styles map to shader shapes', () {
    expect(sdfShape(const ModuleStyle()), (
      kind: 0.0,
      half: 512.0,
      radius: 0.0,
      bleed: 1.0,
    ));
    expect(
      sdfShape(const ModuleStyle(shape: ModuleShape.rounded, radius: 0.5)),
      (kind: 0.0, half: 512.0, radius: 512.0, bleed: 0.0),
    );
    expect(
      sdfShape(const ModuleStyle(shape: ModuleShape.circle, scale: 0.5))!.half,
      256,
    );
    expect(sdfShape(const ModuleStyle(shape: ModuleShape.diamond))!.kind, 2);
    expect(sdfShape(const ModuleStyle(shape: ModuleShape.liquid)), isNull);
    expect(sdfShape(const ModuleStyle(shape: ModuleShape.connected)), isNull);
  });
}
