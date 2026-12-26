import 'dart:typed_data';

import 'package:quail/src/api/qr_encoder.dart';
import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/stream/crc32.dart';
import 'package:quail/src/stream/frame_blocks.dart';
import 'package:quail/src/stream/qr_stream_frame.dart';
import 'package:quail/src/stream/robust_soliton.dart';

/// A file sent from a screen to a camera as an endless series of codes
/// (ADR 0076): an LT fountain code with the robust soliton distribution.
/// Frame n XORs blocks picked by its seed; a receiver needs any set of
/// frames a little larger than [blocks], in any order, so lost frames cost
/// only time. Show frames in a loop with `QuailDataStream` in
/// quail_flutter and collect them with `QrStreamReceiver`.
final class QrDataStream {
  /// Prepares [data] in blocks of [blockSize] bytes (1 to 65535) as
  /// stream [streamId] (0 to 65535).
  factory(Uint8List data, {int streamId = 1, int blockSize = 96}) {
    if (data.isEmpty || blockSize < 1 || blockSize > 0xFFFF) {
      throw ArgumentError.value(blockSize, 'blockSize', 'or empty data');
    }
    final k = (data.length + blockSize - 1) ~/ blockSize;
    final padded = Uint8List(k * blockSize)..setAll(0, data);
    return QrDataStream._(
      padded,
      data.length,
      streamId & 0xFFFF,
      blockSize,
      crc32(data),
      solitonCdf(k),
    );
  }

  new _(
    this._padded,
    this.length,
    this.streamId,
    this.blockSize,
    this.crc,
    this._cdf,
  );

  final Uint8List _padded;
  final List<double> _cdf;

  /// Bytes in the file.
  final int length;

  /// The stream's id.
  final int streamId;

  /// Bytes per block.
  final int blockSize;

  /// CRC-32 of the file.
  final int crc;

  /// Blocks in the file.
  int get blocks => _padded.length ~/ blockSize;

  /// Frame [n], from 0 on; frames repeat after 2^32 - 1.
  QrStreamFrame frame(int n) {
    final seed = n % 0xFFFFFFFF + 1;
    final payload = Uint8List(blockSize);
    for (final b in frameBlocks(seed, streamId, blocks, _cdf)) {
      for (var i = 0; i < blockSize; i++) {
        payload[i] ^= _padded[b * blockSize + i];
      }
    }
    return QrStreamFrame(
      streamId: streamId,
      length: length,
      blockSize: blockSize,
      seed: seed,
      crc: crc,
      payload: payload,
    );
  }

  /// Frame [n] as a code at [ecc], binary, every frame the same version.
  QrCode code(int n, {EccLevel ecc = EccLevel.low}) =>
      QrEncoder(options: EncodeOptions(ecc: ecc, boostEcc: false))
          .encodeBytes(frame(n).toBytes());
}
