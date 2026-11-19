import 'package:quail/src/reader/qr_read_result.dart';

/// A code followed across frames, identified by format and payload.
final class TrackedCode {
  /// Starts tracking [result] seen at frame [index].
  factory(String key, QrReadResult result, int index) = TrackedCode._;

  new _(this.key, this.result, this.lastSeen);

  /// Format and payload identity.
  final String key;

  /// The latest reading.
  QrReadResult result;

  /// Tracker frame index of the latest reading.
  int lastSeen;

  /// Consecutive frames with this code.
  int hits = 1;

  /// Whether it has been reported.
  bool confirmed = false;

  /// Whether [result] comes from the latest frame. Act on content only
  /// when fresh (ADR 0012).
  bool fresh = true;
}
