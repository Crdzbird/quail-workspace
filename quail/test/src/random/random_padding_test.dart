import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/layer_bounds.dart';

const _payload = 'ojo://pair?code=OJO-7Q4K-29XM';

Future<void> main() async {
  await useCore();

  test('looks with an outline get two modules of outer padding', () {
    for (var s = 0; s < 40; s++) {
      final look = _payload.randomLook(seed: s);
      final square = look.style.silhouette == QrSilhouette.square;
      expect(look.style.outerPadding, square ? 0 : 2, reason: '$s');
    }
  });

  test('the caller can set the outer padding', () {
    for (final padding in [0, 1, 5]) {
      final options = QrRandomOptions(
        outlines: [QrSilhouette.circle],
        outerPadding: padding,
      );
      final look = QrRandomizer(options: options).look(_payload, seed: 9);
      expect(look.style.outerPadding, padding);
    }
    for (final padding in [-1, 17]) {
      expect(
        () =>
            QrRandomizer(options: QrRandomOptions(outerPadding: padding))
                .look(_payload, seed: 9),
        throwsArgumentError,
      );
    }
  });

  test('nothing a random look draws leaves its canvas', () {
    const options = QrRandomOptions(
      colors: QrRandomColors(hues: (from: 165, to: 265)),
    );
    for (final (seed, logo) in [
      (97, false),
      (776, true),
      (1068, false),
      (1164, true),
      (388, true),
      for (var s = 0; s < 60; s++) (s * 7919, s.isOdd),
    ]) {
      final look = const QrRandomizer(options: options)
          .look(_payload, seed: seed, logo: logo);
      final code = QrEncoder(options: look.encodeOptions).encode(_payload);
      final g = QrRenderer(style: look.style).geometry(code);
      for (final layer in g.layers) {
        final b = layerBounds(layer);
        expect(b.left, greaterThanOrEqualTo(0), reason: '$seed ${layer.role}');
        expect(b.top, greaterThanOrEqualTo(0), reason: '$seed ${layer.role}');
        expect(b.right, lessThanOrEqualTo(g.width), reason: '$seed');
        expect(b.bottom, lessThanOrEqualTo(g.height), reason: '$seed');
      }
    }
  });
}
