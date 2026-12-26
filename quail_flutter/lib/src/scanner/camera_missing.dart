part of 'scanner_failure.dart';

/// The device has no camera the source can use.
final class CameraMissing extends ScannerFailure {
  /// Creates the failure.
  const factory() = CameraMissing._;

  const new _();
}
