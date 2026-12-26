import 'dart:typed_data';

import 'package:quail/src/stream/crc32.dart';
import 'package:quail/src/stream/frame_blocks.dart';
import 'package:quail/src/stream/qr_stream_frame.dart';
import 'package:quail/src/stream/robust_soliton.dart';

/// Decodes one stream by Gaussian elimination over GF(2) (ADR 0076): each
/// frame is a row of the blocks it XORs, reduced against the rows kept so
/// far as it arrives; a row that adds nothing is dropped, and once [k]
/// rows are kept every block is solved by back substitution.
final class StreamDecoder {
  /// A decoder for the stream of [first].
  factory(QrStreamFrame first) = StreamDecoder._;

  new _(QrStreamFrame first)
    : k = first.blocks,
      _words = (first.blocks + 31) >> 5,
      _cdf = solitonCdf(first.blocks);

  /// Blocks in the file.
  final int k;
  final int _words;
  final List<double> _cdf;
  final Map<int, (Uint32List, Uint8List)> _rows = {};
  final Set<int> _seeds = {};

  /// Distinct frames taken.
  int frames = 0;

  /// Frames seen before and ignored.
  int duplicates = 0;

  /// Frames that added information; the file is solved at [k].
  int get useful => _rows.length;

  bool _has(Uint32List row, int bit) => (row[bit >> 5] >> (bit & 31)) & 1 == 1;

  int _lowest(Uint32List row, int from) {
    for (var bit = from; bit < k; bit++) {
      if (row[bit >> 5] == 0) {
        bit |= 31;
        continue;
      }
      if (_has(row, bit)) {
        return bit;
      }
    }
    return -1;
  }

  void _xor(List<int> into, List<int> other) {
    for (var i = 0; i < into.length; i++) {
      into[i] ^= other[i];
    }
  }

  /// Adds [f]; returns the file when it completes and its CRC matches.
  Uint8List? add(QrStreamFrame f) {
    if (!_seeds.add(f.seed)) {
      duplicates++;
      return null;
    }
    frames++;
    final row = Uint32List(_words);
    for (final b in frameBlocks(f.seed, f.streamId, k, _cdf)) {
      row[b >> 5] |= 1 << (b & 31);
    }
    final data = Uint8List.fromList(f.payload);
    var c = _lowest(row, 0);
    for (var kept = _rows[c]; kept != null; kept = _rows[c]) {
      _xor(row, kept.$1);
      _xor(data, kept.$2);
      c = _lowest(row, c);
    }
    if (c < 0) {
      return null;
    }
    _rows[c] = (row, data);
    return useful < k ? null : _solve(f);
  }

  Uint8List? _solve(QrStreamFrame f) {
    final file = Uint8List(k * f.blockSize);
    for (var c = k - 1; c >= 0; c--) {
      final (row, data) = _rows[c]!;
      for (var j = _lowest(row, c + 1); j >= 0; j = _lowest(row, j + 1)) {
        _xor(data, _rows[j]!.$2);
      }
      file.setAll(c * f.blockSize, data);
    }
    final out = Uint8List.sublistView(file, 0, f.length);
    return crc32(out) == f.crc ? out : null;
  }
}
