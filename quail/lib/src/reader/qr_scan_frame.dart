import 'package:quail/src/reader/qr_frame_quality.dart';
import 'package:quail/src/reader/qr_read_result.dart';

/// Everything one frame produced.
final class QrScanFrame {
  /// Creates a frame result.
  const factory({
    required List<QrReadResult> results,
    required int frameId,
    required Duration elapsed,
    required int passes,
    required bool detected,
    int width,
    int height,
    Duration? timestamp,
    int dropped,
    QrFrameQuality? quality,
  }) = QrScanFrame._;

  const new _({
    required this.results,
    required this.frameId,
    required this.elapsed,
    required this.passes,
    required this.detected,
    this.width = 0,
    this.height = 0,
    this.timestamp,
    this.dropped = 0,
    this.quality,
  });

  /// Decoded symbols (and undecoded ones when the caller asked for them).
  final List<QrReadResult> results;

  /// The caller's frame number.
  final int frameId;

  /// Decoding time of this frame.
  final Duration elapsed;

  /// Reader passes run.
  final int passes;

  /// Whether a symbol was seen, decoded or not (the "finder patterns found
  /// but decode failed" signal of R18 when [results] has none decoded).
  final bool detected;

  /// Width of the frame as read (after rotation), in pixels.
  final int width;

  /// Height of the frame as read (after rotation), in pixels.
  final int height;

  /// The caller's capture time.
  final Duration? timestamp;

  /// Frames skipped before this one because the reader was busy.
  final int dropped;

  /// Frame quality, when the pipeline measures it.
  final QrFrameQuality? quality;

  /// A copy reporting [count] dropped frames.
  QrScanFrame withDropped(int count) => QrScanFrame(
    results: results,
    frameId: frameId,
    elapsed: elapsed,
    passes: passes,
    detected: detected,
    width: width,
    height: height,
    timestamp: timestamp,
    dropped: count,
    quality: quality,
  );
}
