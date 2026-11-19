import 'package:quail/src/reference/segment_mode.dart';

/// One encoded segment: mode, character count and data bits.
final class Segment {
  /// Creates a segment from already encoded [bits].
  const factory({
    required SegmentMode mode,
    required int numChars,
    required List<bool> bits,
  }) = Segment._;

  const new _({required this.mode, required this.numChars, required this.bits});

  /// The data mode.
  final SegmentMode mode;

  /// Characters for the count indicator (bytes in byte mode).
  final int numChars;

  /// The encoded data bits, without mode and count indicators.
  final List<bool> bits;
}
