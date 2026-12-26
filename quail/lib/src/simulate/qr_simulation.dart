import 'package:meta/meta.dart';
import 'package:quail/src/simulate/qr_condition.dart';

/// What the scan simulator found (ADR 0048): for each condition, whether
/// the code read at each level tried.
@immutable
final class QrSimulation {
  /// Creates a result.
  const factory(Map<QrCondition, List<bool>> reads) = QrSimulation._;

  const new _(this.reads);

  /// Read or not at each level of `QrCondition.levels`, per condition.
  final Map<QrCondition, List<bool>> reads;

  /// The worst level of [condition] that still read before the first
  /// failure, or null when even the mildest level failed.
  double? limitOf(QrCondition condition) {
    final results = reads[condition] ?? const [];
    double? limit;
    for (var i = 0; i < results.length && results[i]; i++) {
      limit = condition.levels[i];
    }
    return limit;
  }
}
