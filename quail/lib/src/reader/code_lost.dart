part of 'scan_event.dart';

/// A confirmed code has not been seen for `lostAfter` frames.
final class CodeLost extends ScanEvent {
  /// Creates the event.
  const factory(TrackedCode code) = CodeLost._;

  const new _(this.code);

  /// The code, with its last (no longer fresh) reading.
  final TrackedCode code;
}
