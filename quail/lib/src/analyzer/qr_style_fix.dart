import 'package:quail/src/analyzer/qr_envelope_violation.dart';
import 'package:quail/src/analyzer/qr_style_change.dart';
import 'package:quail/src/api/qr_logo.dart';
import 'package:quail/src/api/qr_style.dart';

/// What `QrStyleFixer.fix` returns: the fixed style and logo, the changes
/// made, and the bounds it could not reach.
final class QrStyleFix {
  /// Creates a result.
  const factory({
    required QrStyle style,
    required QrLogo? logo,
    required List<QrStyleChange> changes,
    required List<QrEnvelopeViolation> remaining,
  }) = QrStyleFix._;

  const new _({
    required this.style,
    required this.logo,
    required this.changes,
    required this.remaining,
  });

  /// The fixed style.
  final QrStyle style;

  /// The fixed logo, or null without one.
  final QrLogo? logo;

  /// Every change, in the order it was made; empty when nothing changed.
  final List<QrStyleChange> changes;

  /// Envelope violations left after fixing; empty when the result is inside.
  final List<QrEnvelopeViolation> remaining;

  /// Whether the fixed style is inside the safe envelope.
  bool get inside => remaining.isEmpty;
}
