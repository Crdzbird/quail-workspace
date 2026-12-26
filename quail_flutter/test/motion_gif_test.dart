import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/motion_export/gif_palette.dart';
import 'package:quail_flutter/src/motion_export/motion_frames.dart';

import 'helpers/shaders.dart';

const QuailCode _code = QuailCode(
  data: 'https://example.com/motion',
  brushes: QuailBrushes(
    foreground: LinearGradientBrush(
      colors: [Color(0xFF0B1F3A), Color(0xFF7B1F99)],
    ),
  ),
);

void main() {
  testWidgets('the GIF decodes to exactly the frames it encoded', (t) async {
    await loadTestShaders(t);
    final ok = await t.runAsync(() async {
      final rgba = await motionFrames(_code, frames: 6, size: 96);
      final gif = await codeGif(_code, frames: 6, size: 96);
      final (palette, indexed) = gifPalette(rgba);
      final codec = await ui.instantiateImageCodec(gif.bytes);
      expect(codec.frameCount, 6);
      var same = true;
      for (var f = 0; f < 6; f++) {
        final frame = (await codec.getNextFrame()).image;
        final px = (await frame.toByteData())!.buffer.asUint8List();
        for (var i = 0; i < indexed[f].length; i++) {
          final p = indexed[f][i] * 3;
          same &=
              px[4 * i] == palette[p] &&
              px[4 * i + 1] == palette[p + 1] &&
              px[4 * i + 2] == palette[p + 2];
        }
      }
      return (same, gif.reads, gif.readableFrom);
    });
    final (same, reads, from) = ok!;
    expect(same, isTrue);
    expect(reads.first, isFalse);
    expect(reads.last, isTrue);
    expect(from, isNotNull);
  });

  test('readableFrom needs a readable end', () {
    expect(
      QrMotionGif(Uint8List(0), const [false, true, true]).readableFrom,
      1,
    );
    expect(QrMotionGif(Uint8List(0), const [true, false]).readableFrom, isNull);
  });
}
