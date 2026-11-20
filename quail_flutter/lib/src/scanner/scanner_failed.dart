part of 'scanner_state.dart';

/// Stopped by [failure].
final class ScannerFailed extends ScannerState {
  /// Creates the state.
  const factory(ScannerFailure failure) = ScannerFailed._;

  const new _(this.failure);

  /// Why.
  final ScannerFailure failure;
}
