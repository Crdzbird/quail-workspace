import 'dart:convert';

import 'package:quail/src/content/qr_content.dart';

String _stamp(DateTime t) {
  final iso = t.toUtc().toIso8601String().replaceAll(RegExp('[-:]'), '');
  return '${iso.substring(0, 15)}Z';
}

String _uid(String event) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(event)) {
    h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF;
  }
  return '${h.toRadixString(16).padLeft(8, '0')}@quail';
}

/// [event] as an iCalendar file (RFC 5545) with the UID and DTSTAMP that
/// calendar apps need; [now] is the stamp time.
String icsFile(CalendarContent event, DateTime now) {
  final body = event.toPayload();
  const head = 'BEGIN:VEVENT\r\n';
  final stamped = body.replaceFirst(
    head,
    '${head}UID:${_uid(body)}\r\nDTSTAMP:${_stamp(now)}\r\n',
  );
  return 'BEGIN:VCALENDAR\r\nVERSION:2.0\r\nPRODID:-//quail//EN\r\n'
      '$stamped\r\nEND:VCALENDAR\r\n';
}
