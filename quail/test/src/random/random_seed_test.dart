import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/golden_case.dart';

const _payload = 'ojo://pair?code=OJO-7Q4K-29XM';

final QrRandomOptions _ojo = QrRandomOptions(
  moduleShapes: const [
    ModuleShape.square,
    ModuleShape.rounded,
    ModuleShape.circle,
    ModuleShape.connected,
    ModuleShape.liquid,
  ],
  outlines: [
    QrSilhouette.square,
    QrSilhouette.roundedSquare(0.5),
    QrSilhouette.squircle(),
    QrSilhouette.squircle(6),
  ],
  decorations: const [DecorationPattern.modules],
  logoShare: (min: 0.15, max: 0.18),
  colors: const QrRandomColors(hues: (from: 165, to: 265)),
);

String _signature(QrRandomLook look) {
  final code = QrEncoder(options: look.encodeOptions).encode(_payload);
  final ir = QrRenderer(style: look.style).geometry(code).ir;
  final c = look.colors;
  return [
    fnv1a64(ir),
    for (final f in [c.background, ...c.fills, c.eyes]) f.argb,
    c.angle,
    look.logo?.share,
    look.logo?.shape,
  ].join(' ');
}

Future<void> main() async {
  await useCore();

  test('neighbouring seeds give different looks', () {
    final randomizer = QrRandomizer(options: _ojo);
    final looks = [
      for (var s = 0; s < 64; s++)
        randomizer.look(_payload, seed: s, logo: true),
    ];
    var rerolled = 0;
    for (var s = 0; s < looks.length; s++) {
      final look = looks[s];
      expect(look.inside, isTrue, reason: '$s');
      expect(look.report.verdict, QrScanVerdict.ok, reason: '$s');
      rerolled += look.seed == s ? 0 : 1;
      if (s > 0) {
        expect(
          _signature(look),
          isNot(_signature(looks[s - 1])),
          reason: 'seeds ${s - 1} and $s',
        );
      }
    }
    expect(rerolled, greaterThan(0));
  });

  test('a re-rolled look comes back from its own seed', () {
    final randomizer = QrRandomizer(options: _ojo);
    for (var s = 0; s < 32; s++) {
      final look = randomizer.look(_payload, seed: s, logo: true);
      final again = randomizer.look(_payload, seed: look.seed, logo: true);
      expect(again.seed, look.seed, reason: '$s');
      expect(_signature(again), _signature(look), reason: '$s');
    }
  });

  test('re-roll seeds start at the seed and leave its neighbours alone', () {
    for (final seed in [0, 1, 41, 0x7FFFFFFF, 0xFFFFFFFF, -3]) {
      expect(QrRandomizer.retrySeed(seed, 0), seed);
      final tries = [
        for (var i = 1; i < QrRandomizer.tries; i++)
          QrRandomizer.retrySeed(seed, i),
      ];
      expect(tries.toSet(), hasLength(QrRandomizer.tries - 1));
      for (final t in tries) {
        expect(t, inInclusiveRange(0, 0xFFFFFFFF));
        final gap = (t - (seed & 0xFFFFFFFF)) & 0xFFFFFFFF;
        expect(gap, greaterThan(QrRandomizer.tries), reason: '$seed');
        expect(gap, lessThan(0x100000000 - QrRandomizer.tries));
      }
    }
  });
}
