import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/scene/layer_path.dart';

void main() {
  const data = 'https://example.com/scene/fit';

  test('raises the error correction level until the logo fits', () {
    final scene = buildScene(
      data: data,
      encodeOptions: const EncodeOptions(ecc: EccLevel.low, boostEcc: false),
      logo: const QrLogo(width: 6, height: 6),
    );
    expect(scene.logoVerdict, LogoVerdict.exceedsBudget);
    expect(scene.code.ecc.index, greaterThan(EccLevel.low.index));
    expect(scene.logoRect, isNotNull);
  });

  test('shrinks the logo when raising is off, drops it when nothing fits', () {
    final shrunk = buildScene(
      data: data,
      encodeOptions: const EncodeOptions(ecc: EccLevel.low, boostEcc: false),
      logo: const QrLogo(width: 9, height: 9),
      autoRaiseEcc: false,
    );
    expect(shrunk.code.ecc, EccLevel.low);
    expect(shrunk.logoRect!.width, lessThan(9 * 1024));
    final dropped = buildScene(
      data: data,
      logo: const QrLogo(width: 3, height: 3, centerX: 3, centerY: 3),
    );
    expect(dropped.logoVerdict, LogoVerdict.touchesFunctionPatterns);
    expect(dropped.logoRect, isNull);
    expect(dropped.logoClip, isNull);
  });

  test('the logo clip leaves kept alignment patterns visible', () {
    final scene = buildScene(
      data: data,
      encodeOptions: const EncodeOptions(ecc: EccLevel.high, minVersion: 10),
      logo: const QrLogo(width: 9, height: 9, shape: LogoShape.roundedRect),
    );
    final rect = scene.logoRect!;
    expect(scene.logoClip!.contains(rect.center), isFalse);
    expect(
      scene.logoClip!.contains(rect.topLeft + const Offset(600, 600)),
      isTrue,
    );
    final circle = buildScene(
      data: data,
      logo: const QrLogo(width: 5, height: 5, shape: LogoShape.circle),
    );
    expect(circle.logoClip!.contains(circle.logoRect!.center), isTrue);
  });

  test('layer paths cover every role of the geometry', () {
    final scene = buildScene(
      data: data,
      style: const QrStyle(timingAsData: false),
    );
    final roles = scene.layers.map((l) => l.$1).toSet();
    expect(roles, containsAll([LayerRole.data, LayerRole.timing]));
    expect(scene.bounds.width, scene.width);
    final quad = buildLayerPath(
      QrPathLayer(
        role: LayerRole.data,
        verbs: Uint8List.fromList([0, 2, 4]),
        points: Int32List.fromList([0, 0, 10, 10, 20, 0]),
        groups: Uint16List.fromList([0]),
      ),
    );
    expect(quad.getBounds().width, 20);
  });
}
