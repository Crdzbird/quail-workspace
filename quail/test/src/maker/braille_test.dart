import 'package:quail/quail.dart';
import 'package:test/test.dart';

const Map<String, String> _alphabet = {
  'a': '1',
  'b': '12',
  'c': '14',
  'd': '145',
  'e': '15',
  'f': '124',
  'g': '1245',
  'h': '125',
  'i': '24',
  'j': '245',
  'k': '13',
  'l': '123',
  'm': '134',
  'n': '1345',
  'o': '135',
  'p': '1234',
  'q': '12345',
  'r': '1235',
  's': '234',
  't': '2345',
  'u': '136',
  'v': '1236',
  'w': '2456',
  'x': '1346',
  'y': '13456',
  'z': '1356',
};

String _dots(int cell) => [
  for (var d = 1; d <= 6; d++)
    if (cell >> (d - 1) & 1 == 1) '$d',
].join();

String _unicode(String text) =>
    String.fromCharCodes(brailleCells(text).map((c) => 0x2800 + c));

void main() {
  test('every letter has its standard dots', () {
    for (final MapEntry(key: letter, value: dots) in _alphabet.entries) {
      expect(brailleCells(letter).map(_dots), [dots], reason: letter);
      expect(brailleCells(letter.toUpperCase()).map(_dots), [dots]);
    }
  });

  test('digits take the number sign, as Unicode braille spells it', () {
    expect(_unicode('hello'), '\u2813\u2811\u2807\u2807\u2815');
    expect(
      _unicode('room 42'),
      '\u2817\u2815\u2815\u280D\u2800\u283C\u2819\u2803',
    );
    expect(
      _unicode('1234567890'),
      '\u283C\u2801\u2803\u2809\u2819\u2811'
      '\u280B\u281B\u2813\u280A\u281A',
    );
    expect(_unicode('2b'), '\u283C\u2803\u2830\u2803');
    expect(_unicode('1z'), '\u283C\u2801\u2835');
    expect(_unicode('1 a'), '\u283C\u2801\u2800\u2801');
  });

  test('other characters are refused', () {
    expect(() => brailleCells('a-b'), throwsArgumentError);
    expect(() => brailleCells('caf\u00e9'), throwsArgumentError);
    expect(brailleCells(''), isEmpty);
  });
}
