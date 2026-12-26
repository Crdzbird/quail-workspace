import 'package:quail/src/api/keyed_value.dart';
import 'package:quail/src/guard/guard_code.dart';
import 'package:quail/src/guard/guard_severity.dart';

/// One advisory finding of `ContentGuard`.
final class GuardFinding with KeyedValue {
  /// Creates a finding for [code] with a short [detail].
  const factory(GuardCode code, String detail) = GuardFinding._;

  const new _(this.code, this.detail);

  /// What it is about.
  final GuardCode code;

  /// A short explanation, for example the host that triggered it.
  final String detail;

  /// How serious it is.
  GuardSeverity get severity => code.severity;

  @override
  String toString() => 'GuardFinding(${code.name}, $detail)';

  @override
  Object get valueKey => (code, detail);
}
