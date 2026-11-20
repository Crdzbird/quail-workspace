part of 'scanner_failure.dart';

/// Camera access is blocked by a device policy (for example parental
/// controls); the user cannot grant it.
final class CameraRestricted extends ScannerFailure {
  /// Creates the failure.
  const factory() = CameraRestricted._;

  const new _();
}
