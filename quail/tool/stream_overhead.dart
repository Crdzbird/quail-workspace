import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/stream/frame_blocks.dart';
import 'package:quail/src/stream/robust_soliton.dart';

int _peel(int k, int id) {
  final cdf = solitonCdf(k);
  final known = List<bool>.filled(k, false);
  final waiting = <Set<int>>[];
  var got = 0;
  var n = 0;
  while (got < k) {
    final open = frameBlocks(++n, id, k, cdf).where((b) => !known[b]).toSet();
    if (open.length > 1) {
      waiting.add(open);
    }
    final reveal = [if (open.length == 1) open.single];
    while (reveal.isNotEmpty) {
      final b = reveal.removeLast();
      got += known[b] ? 0 : 1;
      known[b] = true;
      for (final w in waiting) {
        if (w.remove(b) && w.length == 1) {
          reveal.add(w.single);
        }
      }
      waiting.removeWhere((w) => w.length <= 1);
    }
  }
  return n;
}

int _eliminate(int k, int id) {
  final data = Uint8List.fromList(List.generate(k * 16, (i) => i * 7 & 255));
  final stream = QrDataStream(data, streamId: id, blockSize: 16);
  final receiver = QrStreamReceiver();
  var n = 0;
  while (receiver.addBytes(stream.frame(n++).toBytes()) == null) {}
  return n;
}

/// Frames needed per block by the receiver's elimination and by peeling,
/// over 1,000 streams per block count, and the code version of a frame
/// per block size: `dart run tool/stream_overhead.dart` (ADR 0076).
void main() {
  for (final k in [8, 16, 32, 64, 128, 256]) {
    final counts = [for (var t = 1; t <= 1000; t++) _eliminate(k, t)]..sort();
    final peel = [for (var t = 1; t <= 1000; t++) _peel(k, t)];
    String f(num v) => (v / k).toStringAsFixed(3);
    final mean = counts.reduce((a, b) => a + b) / 1000;
    final peeled = peel.reduce((a, b) => a + b) / 1000;
    stdout.writeln(
      '$k blocks: mean ${f(mean)}, median ${f(counts[500])}, '
      '95th ${f(counts[950])}, worst ${f(counts.last)}; '
      'peeling mean ${f(peeled)}',
    );
  }
  for (final b in [32, 64, 96, 128, 256]) {
    final s = QrDataStream(Uint8List(1000), blockSize: b);
    stdout.writeln(
      'block $b: frame ${s.frame(0).toBytes().length} bytes, '
      'version ${s.code(0).version} at L',
    );
  }
}
