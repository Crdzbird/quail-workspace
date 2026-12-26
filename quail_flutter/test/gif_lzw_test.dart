import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/src/motion_export/gif_writer.dart';

void main() {
  testWidgets('LZW survives table resets on noisy frames', (tester) async {
    const w = 220;
    const h = 200;
    final random = Random(5);
    final palette = Uint8List.fromList(
      List.generate(768, (i) => (i * 37) % 256),
    );
    final frames = [
      Uint8List.fromList(List.generate(w * h, (_) => random.nextInt(256))),
      Uint8List.fromList(List.generate(w * h, (i) => (i ~/ 7) % 256)),
    ];
    final same = await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(
        gifFile(w, h, palette, frames, [5, 5]),
      );
      var ok = codec.frameCount == 2;
      for (final f in frames) {
        final image = (await codec.getNextFrame()).image;
        final px = (await image.toByteData())!.buffer.asUint8List();
        for (var i = 0; i < f.length; i++) {
          ok &=
              px[4 * i] == palette[3 * f[i]] &&
              px[4 * i + 1] == palette[3 * f[i] + 1] &&
              px[4 * i + 2] == palette[3 * f[i] + 2];
        }
      }
      return ok;
    });
    expect(same, isTrue);
  });
}
