part of 'scan_event.dart';

/// A confirmed code was seen again in a new place.
final class CodeUpdated extends ScanEvent {
  /// Creates the event.
  const factory(TrackedCode code) = CodeUpdated._;

  const new _(this.code);

  /// The code.
  final TrackedCode code;
}
