part of 'scanner_failure.dart';

/// The source failed for another reason.
final class SourceFailed extends ScannerFailure {
  /// Creates the failure around [error].
  const factory(Object error) = SourceFailed._;

  const new _(this.error);

  /// What the source threw.
  final Object error;

  @override
  String toString() => 'SourceFailed($error)';
}
