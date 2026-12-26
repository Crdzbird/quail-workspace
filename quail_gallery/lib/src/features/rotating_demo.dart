import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_trust/quail_trust.dart';

final QrRotatingCode _codes = QrRotatingCode(
  utf8.encode('gallery demo secret, not for use'),
  period: const Duration(seconds: 5),
);

const String _ticket = 'https://example.com/ticket/0042';

Future<String> _stale() async {
  final old = await _codes.payloadAt(
    _ticket,
    DateTime.now().subtract(const Duration(minutes: 2)),
  );
  final check = await _codes.verify(old);
  return 'a screenshot from 2 minutes ago: ${check.status.name}';
}

/// A ticket that changes every five seconds, and what the check says of an
/// old screenshot of it.
Widget rotatingDemo() => Row(
  children: [
    SizedBox.square(
      dimension: 170,
      child: QuailRotatingCode(
        period: _codes.period,
        payloadAt: (now) => _codes.payloadAt(_ticket, now),
      ),
    ),
    const SizedBox(width: 16),
    FutureBuilder<String>(
      future: _stale(),
      builder: (_, s) => Text(s.data ?? ''),
    ),
  ],
);
