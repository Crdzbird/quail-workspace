part 'camera_restricted.dart';
part 'camera_missing.dart';
part 'camera_permission_denied.dart';
part 'source_failed.dart';

/// Why a scanner cannot run (ADR 0019). Sources throw these from `start`;
/// anything else they throw becomes [SourceFailed].
sealed class ScannerFailure implements Exception {
  const new();
}
