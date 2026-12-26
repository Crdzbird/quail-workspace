import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/stream/crc32.dart';
import 'package:quail/src/stream/frame_blocks.dart';
import 'package:quail/src/stream/robust_soliton.dart';
import 'package:quail/src/stream/stream_random.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

Uint8List _file(int length, int salt) =>
    Uint8List.fromList(List.generate(length, (i) => (i * 31 + salt) & 255));

void main() {
  setUpAll(useCore);

  test('every platform picks the same blocks', () {
    expect(crc32('123456789'.codeUnits), 0xCBF43926);
    final r = StreamRandom(1);
    expect([r.next(), r.next()], [524866043, 2877414208]);
    final cdf = solitonCdf(64);
    expect(cdf.first, closeTo(0.0623159, 1e-6));
    expect(cdf.last, 1);
    expect(frameBlocks(1, 9, 64, cdf), [33, 49]);
    expect(frameBlocks(6, 9, 64, cdf), [56, 57]);
  });

  test('30% of frames lost, the rest shuffled and repeated', () {
    final data = _file(3000, 5);
    final stream = QrDataStream(data, streamId: 77, blockSize: 64);
    expect(stream.blocks, 47);
    final random = Random(3);
    final sent = [
      for (var n = 0; n < 3 * stream.blocks; n++)
        if (random.nextDouble() >= 0.3) stream.frame(n).toBytes(),
    ]..shuffle(random);
    final receiver = QrStreamReceiver();
    Uint8List? file;
    for (final bytes in [...sent.take(10), ...sent]) {
      file ??= receiver.addBytes(bytes);
    }
    expect(file, data);
    final p = receiver.progress!;
    expect((p.streamId, p.blocks, p.done, p.fraction), (77, 47, true, 1.0));
    expect(p.duplicates, greaterThan(0));
    expect(p.frames, lessThan(1.5 * 47));
    expect(receiver.addBytes('not a frame'.codeUnits), isNull);
  });

  test('rendered frames read back into the file', () {
    final data = _file(500, 9);
    final stream = QrDataStream(data, blockSize: 80);
    final receiver = QrStreamReceiver();
    Uint8List? file;
    var version = 0;
    for (var n = 0; file == null && n < 30; n++) {
      final code = stream.code(n);
      version = n == 0 ? code.version : version;
      expect(code.version, version);
      final raster = const QrRenderer().geometry(code).rasterize(3);
      final read = decodeFrame(
        FrameView(
          pixels: raster.gray,
          width: raster.width,
          height: raster.height,
        ),
      ).results.single;
      expect(read.rawBytes, stream.frame(n).toBytes());
      file = receiver.add(read);
    }
    expect(file, data);
  });

  test('frames needed per block, 100 streams of 64 blocks', () {
    var frames = 0;
    for (var t = 0; t < 100; t++) {
      final stream = QrDataStream(
        _file(64 * 16, t),
        streamId: t,
        blockSize: 16,
      );
      final receiver = QrStreamReceiver();
      var n = 0;
      while (receiver.addBytes(stream.frame(n++).toBytes()) == null) {}
      frames += n;
    }
    expect(frames / 100 / 64, lessThan(1.1));
  });
}
