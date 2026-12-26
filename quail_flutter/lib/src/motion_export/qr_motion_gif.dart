import 'package:flutter/foundation.dart';

/// An animated GIF of a code's motion and what the scan check found
/// (ADR 0059).
@immutable
final class QrMotionGif {
  /// Creates a result.
  const factory(Uint8List bytes, List<bool> reads) = QrMotionGif._;

  const new _(this.bytes, this.reads);

  /// The GIF file.
  final Uint8List bytes;

  /// Whether quail read the code in each frame, in order.
  final List<bool> reads;

  /// The first frame from which every later frame reads, or null when the
  /// last frame does not read.
  int? get readableFrom {
    if (reads.isEmpty || !reads.last) {
      return null;
    }
    var i = reads.length - 1;
    while (i > 0 && reads[i - 1]) {
      i--;
    }
    return i;
  }
}
