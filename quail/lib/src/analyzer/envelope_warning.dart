import 'dart:async';

import 'package:quail/src/analyzer/qr_envelope_violation.dart';

/// Receives a style outside the safe envelope in debug builds: what was
/// checked and why it is outside.
typedef QrEnvelopeWarning = void Function(
  String subject,
  List<QrEnvelopeViolation> violations,
);

void _print(String subject, List<QrEnvelopeViolation> violations) =>
    Zone.current.print(
      'quail: $subject is outside the safe envelope '
      '(${violations.map((v) => v.name).join(', ')}); '
      'see docs/safe-envelope.md',
    );

/// Where `Quail.onEnvelopeWarning` sends warnings (ADR 0022).
QrEnvelopeWarning envelopeWarning = _print;

final Set<int> _reported = {};

/// Reports [violations] of [key] through [envelopeWarning] the first
/// time they are seen. Returns true, so it can run inside an `assert`.
bool debugReportEnvelope(
  Object key,
  String subject,
  List<QrEnvelopeViolation> violations,
) {
  final seen = Object.hash(key, Object.hashAll(violations));
  if (violations.isNotEmpty && _reported.add(seen)) {
    envelopeWarning(subject, violations);
  }
  return true;
}
