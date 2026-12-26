import 'dart:typed_data';

import 'package:quail/src/reader/qr_read_result.dart';
import 'package:quail/src/stream/qr_stream_frame.dart';
import 'package:quail/src/stream/qr_stream_progress.dart';
import 'package:quail/src/stream/stream_decoder.dart';

/// Collects the frames of data streams (ADR 0076): give it every result
/// the scanner reads (a `TrackedCode`'s result, say), in any order, with
/// repeats and gaps; it returns the file once enough frames arrived and
/// its CRC-32 matches. Codes that are not stream frames are ignored.
final class QrStreamReceiver {
  /// Creates an empty receiver.
  factory() = QrStreamReceiver._;

  new _();

  final Map<(int, int, int, int), StreamDecoder> _streams = {};
  QrStreamProgress? _progress;

  /// Progress of the stream that last received a frame, or null before
  /// the first frame.
  QrStreamProgress? get progress => _progress;

  /// Adds the payload of [result]; returns the whole file when it
  /// completes a stream, or null.
  Uint8List? add(QrReadResult result) => addBytes(result.rawBytes);

  /// Adds one frame's [bytes]; returns the whole file when it completes a
  /// stream, or null.
  Uint8List? addBytes(List<int> bytes) {
    final f = QrStreamFrame.parse(bytes);
    if (f == null) {
      return null;
    }
    final key = (f.streamId, f.length, f.blockSize, f.crc);
    final decoder = _streams.putIfAbsent(key, () => StreamDecoder(f));
    final done = decoder.useful == decoder.k;
    final file = done ? null : decoder.add(f);
    _progress = QrStreamProgress(
      streamId: f.streamId,
      useful: decoder.useful,
      blocks: decoder.k,
      frames: decoder.frames,
      duplicates: decoder.duplicates,
    );
    return file;
  }
}
