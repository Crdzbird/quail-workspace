import 'package:meta/meta.dart';
import 'package:quail/src/reader/qr_read_result.dart';

/// A code followed across frames, identified by format and payload: a
/// snapshot taken when an event about it was made, which never changes.
@immutable
final class TrackedCode {
  /// Creates a snapshot.
  const factory({
    required String key,
    required QrReadResult result,
    required int lastSeen,
    int hits,
    bool confirmed,
    bool fresh,
  }) = TrackedCode._;

  const new _({
    required this.key,
    required this.result,
    required this.lastSeen,
    this.hits = 1,
    this.confirmed = false,
    this.fresh = true,
  });

  /// Format and payload identity.
  final String key;

  /// The latest reading.
  final QrReadResult result;

  /// Tracker frame index of the latest reading.
  final int lastSeen;

  /// Consecutive frames with this code.
  final int hits;

  /// Whether it has been reported.
  final bool confirmed;

  /// Whether [result] comes from the latest frame. Act on content only
  /// when fresh (ADR 0012).
  final bool fresh;
}
