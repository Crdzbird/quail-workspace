/// Dots of the letters a to j, bit `d - 1` for dot `d` (dots 1, 2, 3 down
/// the left column, 4, 5, 6 down the right).
const List<int> _decade = [
  0x01,
  0x03,
  0x09,
  0x19,
  0x11,
  0x0B,
  0x1B,
  0x13,
  0x0A,
  0x1A,
];

/// Letter [i] of a to z: k to t add dot 3 to a to j, u v x y z add dots 3
/// and 6 to a b c d e, and w (added to French braille late) is 2456.
int _letter(int i) => switch (i) {
  < 10 => _decade[i],
  < 20 => _decade[i - 10] | 0x04,
  < 22 => _decade[i - 20] | 0x24,
  22 => 0x3A,
  _ => _decade[i - 21] | 0x24,
};

const int _numberSign = 0x3C;

const int _letterSign = 0x30;

final int _a = 'a'.codeUnitAt(0);

final int _zero = '0'.codeUnitAt(0);

/// [text] in Grade 1 (uncontracted) braille, one cell per entry, bit
/// `d - 1` set for each raised dot `d` (ADR 0067), so a cell plus 0x2800
/// is its Unicode braille character. Letters are folded to lower case
/// (capitals are not marked); a run of digits starts with the number
/// sign (dots 3456) and uses the letters a to j for 1 to 9 and 0; a
/// letter a to j right after a digit gets the grade 1 indicator (dots
/// 56), as Unified English Braille asks; a space is an empty cell and
/// ends the number. Anything else throws an [ArgumentError].
List<int> brailleCells(String text) {
  final cells = <int>[];
  var number = false;
  for (final c in text.toLowerCase().codeUnits) {
    final letter = c - _a;
    final digit = c - _zero;
    if (c == 0x20) {
      cells.add(0);
      number = false;
      continue;
    }
    if (digit >= 0 && digit <= 9) {
      cells
        ..addAll(number ? const <int>[] : const [_numberSign])
        ..add(_letter((digit + 9) % 10));
      number = true;
      continue;
    }
    if (letter < 0 || letter >= 26) {
      throw ArgumentError.value(text, 'text', 'only letters, digits, spaces');
    }
    cells
      ..addAll(number && letter < 10 ? const [_letterSign] : const <int>[])
      ..add(_letter(letter));
    number = false;
  }
  return cells;
}
