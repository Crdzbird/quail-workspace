import 'dart:typed_data';

import 'package:meta/meta.dart';

/// One frame of a data stream (ADR 0076): a 17-byte header and the XOR of
/// the blocks its [seed] picks. The header is a marker byte 0xF5 (never
/// the start of UTF-8 text), then big-endian [streamId] (2 bytes),
/// [length] (4), [blockSize] (2), [seed] (4) and [crc] (4).
@immutable
final class QrStreamFrame {
  /// Creates a frame.
  const factory({
    required int streamId,
    required int length,
    required int blockSize,
    required int seed,
    required int crc,
    required Uint8List payload,
  }) = QrStreamFrame._;

  const new _({
    required this.streamId,
    required this.length,
    required this.blockSize,
    required this.seed,
    required this.crc,
    required this.payload,
  });

  /// Header bytes before the payload.
  static const int headerBytes = 17;

  /// The frame in [bytes], or null when they are not a stream frame.
  static QrStreamFrame? parse(List<int> bytes) {
    if (bytes.length <= headerBytes || bytes[0] != 0xF5) {
      return null;
    }
    final d = ByteData.sublistView(Uint8List.fromList(bytes));
    final frame = QrStreamFrame(
      streamId: d.getUint16(1),
      length: d.getUint32(3),
      blockSize: d.getUint16(7),
      seed: d.getUint32(9),
      crc: d.getUint32(13),
      payload: Uint8List.fromList(bytes.sublist(headerBytes)),
    );
    final ok = frame.blockSize == frame.payload.length && frame.length > 0;
    return ok ? frame : null;
  }

  /// Which stream the frame belongs to, 0 to 65535.
  final int streamId;

  /// Bytes in the whole file.
  final int length;

  /// Bytes per block.
  final int blockSize;

  /// Picks the frame's blocks; 1 to 2^32 - 1.
  final int seed;

  /// CRC-32 of the whole file.
  final int crc;

  /// The XOR of the frame's blocks.
  final Uint8List payload;

  /// Blocks in the file.
  int get blocks => (length + blockSize - 1) ~/ blockSize;

  /// The frame as bytes, header first.
  Uint8List toBytes() {
    final d = ByteData(headerBytes)
      ..setUint8(0, 0xF5)
      ..setUint16(1, streamId)
      ..setUint32(3, length)
      ..setUint16(7, blockSize)
      ..setUint32(9, seed)
      ..setUint32(13, crc);
    return Uint8List.fromList([...d.buffer.asUint8List(), ...payload]);
  }
}
