import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/reader/tracked_code.dart';

/// The tracker's own record of a code, which it updates every frame; events
/// carry [snapshot]s of it.
final class TrackedEntry {
  /// Starts tracking [result] seen at frame [lastSeen].
  factory(String key, QrReadResult result, int lastSeen) = TrackedEntry._;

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

  /// Whether [result] comes from the latest frame.
  bool fresh = true;

  /// What the entry holds now.
  TrackedCode get snapshot => TrackedCode(
    key: key,
    result: result,
    lastSeen: lastSeen,
    hits: hits,
    confirmed: confirmed,
    fresh: fresh,
  );
}
