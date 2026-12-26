import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail_trust/quail_trust.dart';
import 'package:test/test.dart';

String _read(String text) {
  final code = const QrEncoder().encode(text);
  final raster = const QrRenderer().geometry(code).rasterize(4);
  return decodeFrame(
    FrameView(
      pixels: Uint8List.fromList(raster.gray),
      width: raster.width,
      height: raster.height,
    ),
    pipeline: QrReadPipeline.thorough,
  ).results.single.text!;
}

void main() {
  setUpAll(Quail.initialize);

  test('five share codes render, read back and any three restore', () {
    const payload = 'WIFI:T:WPA;S:Lab;P:three-of-five-keys-2027;;';
    final shares = shareSecret(payload, threshold: 3, count: 5);
    final read = [for (final s in shares) _read(s)];
    expect(read, shares);
    for (final pick in [
      [0, 1, 2],
      [4, 2, 0],
      [1, 3, 4],
    ]) {
      final r = combineShares([for (final i in pick) read[i]]);
      expect((r.status, r.payload), (QrShareStatus.restored, payload));
    }
    final two = combineShares([read[3], read[1]]);
    expect((two.status, two.payload), (QrShareStatus.tooFew, null));
    expect(shares.first.length, 7 + (8 + payload.length + 8 + 4) * 3 ~/ 2);
    expect(const QrEncoder().encode(shares.first).version, 5);
    expect(const QrEncoder().encode(payload).version, 3);
  });
}
