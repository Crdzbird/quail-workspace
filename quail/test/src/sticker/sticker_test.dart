import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';
import 'sticker_composites.dart';

const List<(int, int)> _moves = [
  (24, 12),
  (-40, 30),
  (60, -50),
  (130, 0),
  (0, -140),
];

void main() {
  setUpAll(useCore);

  test('honest prints are not warned about', () {
    final honest = {
      'paper': paste(paper(), code(legit), 260, 260),
      'poster': paste(poster(1), code(legit), 260, 260),
      'panel': paste(
        paste(poster(2), block(298, 255), 260, 260),
        code(legit),
        260,
        260,
      ),
      'frame': paste(
        paste(
          paste(poster(2), block(262, 40), 260, 260),
          block(256, 255),
          260,
          260,
        ),
        code(legit),
        260,
        260,
      ),
      'two codes': paste(
        paste(poster(6), code(legit, ppm: 5), 140, 260),
        code('https://cafe.example/app', ppm: 5),
        390,
        260,
      ),
    };
    for (final MapEntry(:key, :value) in honest.entries) {
      final check = QrStickerCheck.of(photo(value));
      expect(check.text, startsWith('https://cafe.example/'), reason: key);
      expect(check.warn, isFalse, reason: '$key ${check.reasons}');
    }
    final clean = QrStickerCheck.of(photo(honest['paper']!));
    expect((clean.clean, clean.risk), (true, 0));
  });

  test('stickers over a poster code are warned about', () {
    final swaps = [
      for (final m in [1, 2, 3])
        for (final (dx, dy) in _moves)
          for (final shadow in [false, true])
            swapped(m, dx, dy, shadow: shadow),
      for (final m in [1, 2, 3]) swapped(m, 0, 0, shadow: true),
      swapped(1, 0, 0),
      photo(
        paste(
          paste(poster(4), code(legit), 260, 260),
          code(evil, ppm: 8, margin: 3),
          260,
          260,
          shadow: true,
        ),
      ),
    ];
    for (final s in swaps) {
      final check = QrStickerCheck.of(s);
      expect(check.text, evil);
      expect(check.warn, isTrue, reason: '${check.reasons}');
    }
  });

  test('a second code in the quiet zone weighs most', () {
    final p = paste(paper(), code(legit, ppm: 8), 230, 230);
    final check = QrStickerCheck.of(
      photo(paste(p, code(evil, ppm: 3, margin: 1), 340, 340)),
    );
    expect(check.reasons, contains(QrStickerReason.secondCode));
    expect(check.risk, greaterThanOrEqualTo(0.7));
  });

  test('a sticker hiding the whole white panel without a shadow is missed', () {
    final check = QrStickerCheck.of(swapped(3, 0, 0));
    expect(check.reasons, {QrStickerReason.surroundingsBreak});
    expect(check.warn, isFalse);
    final none = QrStickerCheck.of(photo(Uint8List(side * side)));
    expect((none.text, none.risk), (null, 0));
  });
}
