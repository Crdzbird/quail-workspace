import 'package:quail/src/analyzer/envelope_warning.dart';
import 'package:quail/src/analyzer/qr_envelope_violation.dart';
import 'package:quail/src/analyzer/qr_safe_envelope.dart';
import 'package:quail/src/api/qr_style.dart';
import 'package:quail/src/api/quail_exception.dart';

/// Reports [style] once when it lies outside the safe envelope. A style the
/// core rejects is left for the caller's own error. Returns true, so it can
/// run inside an `assert`.
bool debugCheckStyle(QrStyle style) {
  final List<QrEnvelopeViolation> violations;
  try {
    violations = const QrSafeEnvelope().check(style);
  } on QuailException {
    return true;
  }
  return debugReportEnvelope(style, 'QrStyle', violations);
}
