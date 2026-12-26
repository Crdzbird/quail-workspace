import 'package:meta/meta.dart';
import 'package:quail/src/analyzer/qr_envelope_violation.dart';

/// One change `QrStyleFixer` made, and the envelope bound it answers.
@immutable
final class QrStyleChange {
  /// Creates a change.
  const factory(QrEnvelopeViolation reason, String description) =
      QrStyleChange._;

  const new _(this.reason, this.description);

  /// The bound the old style was past.
  final QrEnvelopeViolation reason;

  /// What changed, in words, such as `data modules: scale 0.6 to 0.8`.
  final String description;

  @override
  String toString() => '${reason.name}: $description';
}
