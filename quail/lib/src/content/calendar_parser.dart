import 'package:quail/src/content/content_parser.dart';
import 'package:quail/src/content/malformed_reason.dart';
import 'package:quail/src/content/qr_content.dart';
import 'package:quail/src/content/vcard_lines.dart';

final RegExp _time = RegExp(
  r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})(Z?))?$',
);

/// An RFC 5545 DATE or DATE-TIME (UTC with `Z`, else floating local).
DateTime? icsTime(String? value) {
  final m = _time.firstMatch(value ?? '');
  if (m == null) {
    return null;
  }
  final v = [for (var i = 1; i <= 6; i++) int.parse(m[i] ?? '0')];
  final t = m[7] == 'Z'
      ? DateTime.utc(v[0], v[1], v[2], v[3], v[4], v[5])
      : DateTime(v[0], v[1], v[2], v[3], v[4], v[5]);
  final sane =
      t.month == v[1] &&
      t.day == v[2] &&
      t.hour == v[3] &&
      t.minute == v[4] &&
      t.second == v[5];
  return sane ? t : null;
}

/// Reads a `BEGIN:VEVENT ... END:VEVENT` event (RFC 5545), with or
/// without a VCALENDAR wrapper.
final class CalendarParser implements ContentParser {
  /// Creates the parser.
  const factory() = CalendarParser._;

  const new _();

  @override
  QrContent? parse(String text) {
    final upper = text.toUpperCase();
    final start = upper.indexOf('BEGIN:VEVENT');
    if (start < 0) {
      return null;
    }
    MalformedContent bad(MalformedReason r) =>
        MalformedContent('calendar', r, text);
    final end = upper.indexOf('END:VEVENT', start);
    if (end < 0) {
      return bad(MalformedReason.missingField);
    }
    final lines = cardLines(text.substring(start, end), limit: 64);
    if (lines == null) {
      return bad(MalformedReason.tooLarge);
    }
    String? one(String key) => [
      for (final (k, v) in lines)
        if (k == key) v,
    ].firstOrNull;
    final begin = icsTime(one('DTSTART'));
    final finish = one('DTEND');
    if (begin == null || (finish != null && icsTime(finish) == null)) {
      return bad(MalformedReason.invalidField);
    }
    return CalendarContent(
      one('SUMMARY') ?? '',
      begin,
      end: icsTime(finish),
      location: one('LOCATION'),
      description: one('DESCRIPTION'),
    );
  }
}
