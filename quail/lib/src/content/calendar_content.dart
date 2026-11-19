part of 'qr_content.dart';

String _icsText(String v) => v
    .replaceAll(r'\', r'\\')
    .replaceAll(';', r'\;')
    .replaceAll(',', r'\,')
    .replaceAll('\n', r'\n');

String _icsTime(DateTime t) {
  final u = t.toUtc();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${u.year.toString().padLeft(4, '0')}${two(u.month)}${two(u.day)}'
      'T${two(u.hour)}${two(u.minute)}${two(u.second)}Z';
}

/// A calendar event (`BEGIN:VEVENT`, RFC 5545).
final class CalendarContent extends QrContent {
  /// Creates an event.
  const factory(
    String summary,
    DateTime start, {
    DateTime? end,
    String? location,
    String? description,
  }) = CalendarContent._;

  const new _(
    this.summary,
    this.start, {
    this.end,
    this.location,
    this.description,
  });

  /// Title.
  final String summary;

  /// Start time.
  final DateTime start;

  /// End time, if any.
  final DateTime? end;

  /// Location, if any.
  final String? location;

  /// Description, if any.
  final String? description;

  @override
  String toPayload() {
    String f(String key, String? v) =>
        v == null ? '' : '$key:${_icsText(v)}\r\n';
    final finish = end;
    return 'BEGIN:VEVENT\r\n${f('SUMMARY', summary)}'
        'DTSTART:${_icsTime(start)}\r\n'
        '${finish == null ? '' : 'DTEND:${_icsTime(finish)}\r\n'}'
        '${f('LOCATION', location)}${f('DESCRIPTION', description)}'
        'END:VEVENT';
  }
}
