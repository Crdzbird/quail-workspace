import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail_trust/quail_trust.dart';
import 'package:test/test.dart';

String _camera(String text) {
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

const String _ana =
    'BEGIN:VCARD\r\nVERSION:3.0\r\nFN:Ana Quail\r\n'
    'TEL:+34 600 123 456\r\nEND:VCARD';

void main() {
  setUpAll(Quail.initialize);

  test('two phones exchange contacts through rendered codes', () async {
    final a = await QrHandshake.start(_ana);
    final b = await QrHandshake.start(
      'MECARD:N:Quail,Ben;TEL:+44 7700 900123;;',
    );
    final versions = <String>[];
    void note(QrHandshake h) => versions.add(
      '${h == a ? 'a' : 'b'} ${h.step.name} '
      '${const QrEncoder().encode(h.code).version}',
    );
    note(a);
    for (var i = 0; i < 2; i++) {
      await b.scan(_camera(a.code));
      note(b);
      await a.scan(_camera(b.code));
      note(a);
    }
    expect((a.step, b.step), (QrHandshakeStep.done, QrHandshakeStep.done));
    expect((a.received, b.received), (b.payload, _ana));
    expect(a.digits, b.digits);
    expect(versions, [
      'a offer 3',
      'b answer 3',
      'a confirm 8',
      'b done 6',
      'a done 8',
    ]);
  });
}
