import 'dart:math';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import '../../helpers/hand_coloring.dart';

const String _text = 'https://example.com/colour-in';

List<(int, int)> _cells(QrColorInPage page, bool Function(int, int) keep) => [
  for (var y = 0; y < page.size; y++)
    for (var x = 0; x < page.size; x++)
      if (keep(x, y)) (x, y),
];

void main() {
  setUpAll(useCore);
  late final page = QrColorInPage(code: const QrEncoder().encode(_text));

  for (final (name, cover, overshoot) in [
    ('neat fills', 1.0, 0.0),
    ('half-covered cells', 0.5, 0.0),
    ('strokes past the edges', 1.0, 0.3),
    ('both at once', 0.6, 0.25),
  ]) {
    test('$name read with no wrong cell', () {
      for (var seed = 1; seed <= 3; seed++) {
        final photo = handColor(
          page,
          cover: cover,
          overshoot: overshoot,
          seed: seed,
        );
        final check = checkColoring(photo, page);
        expect(check.text, _text);
        expect(check.wrong, isEmpty, reason: 'seed $seed');
        expect(check.done, isTrue);
      }
    });
  }

  test('a few missed cells still read, and are named', () {
    final skip = (_cells(page, page.marked)..shuffle(Random(3))).take(5);
    final photo = handColor(page, cover: 0.6, overshoot: 0.2, skip: {...skip});
    final check = checkColoring(photo, page);
    expect(check.reads, isTrue);
    expect(check.missed.toSet(), skip.toSet());
    expect(check.stray, isEmpty);
    expect(check.done, isFalse);
  });

  test('many missed and stray cells stop the read, and are named', () {
    final skip = (_cells(page, page.marked)..shuffle(Random(4))).take(30);
    final light = _cells(
      page,
      (x, y) => !page.code.isDark(x, y) && !page.inFinder(x, y),
    );
    final extra = (light..shuffle(Random(5))).take(10);
    final photo = handColor(
      page,
      cover: 0.6,
      overshoot: 0.2,
      skip: {...skip},
      extra: {...extra},
    );
    final check = checkColoring(photo, page);
    expect(check.reads, isFalse);
    expect(check.located, isTrue);
    expect(check.missed.toSet(), skip.toSet());
    expect(check.stray.toSet(), extra.toSet());
    expect(check.diagnosis, isNull);
  });
}
