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

  test('a sealed code renders, reads back and opens', () async {
    final ana = await QrRecipient.fromSeed(List.generate(32, (i) => 200 - i));
    const payload = 'WIFI:T:WPA;S:Back Office;P:not-for-guests-2027;;';
    final sealed = await QrSealer(ana.publicKey).seal(payload);
    final read = _read(sealed);
    expect(read, sealed);
    final opened = await ana.open(read);
    expect((opened.status, opened.payload), (QrSealStatus.opened, payload));
    expect(sealed.length, 6 + (37 + payload.length + 16) * 3 ~/ 2 + 1);
    expect(const QrEncoder().encode(sealed).version, 7);
    expect(const QrEncoder().encode(payload).version, 4);
  });
}
