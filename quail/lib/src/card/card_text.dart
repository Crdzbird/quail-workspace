import 'package:quail/src/card/qr_card_row.dart';
import 'package:quail/src/card/qr_test_card.dart';

/// The card's title.
const String cardTitle = 'quail phone test card';

/// The lines under the title: how to print and use the card.
const List<String> cardNotes = [
  'Print on A4 at 100%, with no fit to page. Millimetres hold only then.',
  'Scan each code with the phone, left to right; each code names its cell.',
  'Pass the payloads read to QrCardLimits to see what the phone can read.',
];

/// The heading printed above [row].
String rowHeading(QrCardRow row) => '${row.letter}  ${row.title}';

/// Calls [put] with the position in millimetres, font size and text of
/// every line [card] prints: title, notes, row headings and captions;
/// [put]'s last argument asks to centre the text on the position.
void cardLabels(
  QrTestCard card,
  void Function(double x, double y, double size, String text, bool mid) put,
) {
  put(9, 16, 6, cardTitle, false);
  for (final (i, line) in cardNotes.indexed) {
    put(9, 23 + 4.5 * i, 3.2, line, false);
  }
  for (final row in card.rows) {
    final first = card.cells.firstWhere((c) => c.row == row);
    put(9, card.boxOf(first).y - 1, 3.5, rowHeading(row), false);
  }
  for (final c in card.cells) {
    final b = card.boxOf(c);
    put(b.x + card.boxMm / 2, b.y + card.boxMm + 4, 2.8, c.label, true);
  }
}
