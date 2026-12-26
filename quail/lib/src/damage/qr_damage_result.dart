import 'package:meta/meta.dart';

/// What a `scratchTest` found (ADR 0047): the share of the symbol's
/// modules covered by blots at the last successful read of each trial.
@immutable
final class QrDamageResult {
  /// Creates a result from one share per trial.
  const factory(List<double> survived) = QrDamageResult._;

  const new _(this.survived);

  /// Coverage survived by each trial, 0 to 1.
  final List<double> survived;

  /// Mean coverage survived.
  double get mean =>
      survived.isEmpty ? 0 : survived.reduce((a, b) => a + b) / survived.length;

  /// The least coverage any trial survived.
  double get worst =>
      survived.isEmpty ? 0 : survived.reduce((a, b) => a < b ? a : b);
}
