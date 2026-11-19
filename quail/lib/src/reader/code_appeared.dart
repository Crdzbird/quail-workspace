part of 'scan_event.dart';

/// A code was confirmed for the first time (or after its cooldown).
final class CodeAppeared extends ScanEvent {
  /// Creates the event.
  const factory(TrackedCode code) = CodeAppeared._;

  const new _(this.code);

  /// The code.
  final TrackedCode code;
}
