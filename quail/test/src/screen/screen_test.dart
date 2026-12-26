import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/screen/screen_exposure.dart';
import 'package:quail/src/screen/screen_light.dart';
import 'package:quail/src/screen/screen_step.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

void main() {
  setUpAll(useCore);
  late final code = const QrEncoder(options: EncodeOptions(ecc: EccLevel.high))
      .encode('https://example.com/screen/0053');

  test('the two levels average to the background in linear light', () {
    final refused = <int>[];
    for (var level = 0; level < 256; level++) {
      final (a, b) = screenLevels(level, 4);
      final mean = (linearOf(a) + linearOf(b)) / 2;
      expect(levelOf(mean).round(), level);
      expect(linearOf(a) - linearOf(b), lessThan(maxScreenSwing));
      if (screenStep(level, 6).$3 >= maxScreenSwing) {
        refused.add(level);
      }
    }
    expect(refused, [243, 244, 245, 246, 247, 248, 249]);
    expect(() => screenLevels(246, 6), throwsArgumentError);
    expect(screenLevels(128, 8), (136, 119));
    expect(screenLevels(128, 12), (140, 114));
    expect(() => screenLevels(128, 13), throwsArgumentError);
    expect(screenLevels(0, 30), (0, 0));
    expect(screenLevels(255, 4), (255, 255));
  });

  test('people see flat grey, the second frame carries the code', () {
    final f = screenFrames(code);
    expect(f.width, (code.size + 8) * 4);
    expect(f.residue, 0);
    expect(f.perceived().toSet(), {128});
    expect(f.swing, closeTo(0.0617, 0.0001));
    final read = decodeFrame(
      FrameView(pixels: f.second, width: f.width, height: f.width),
      pipeline: QrReadPipeline.stillImage,
    ).results.firstOrNull;
    expect(read?.text, 'https://example.com/screen/0053');
    final seen = f.perceived();
    expect(readScreenCode([seen, seen], f.width, f.width), isNull);
  });

  test('a picture background stays where the swing allows', () {
    final w = (code.size + 8) * 4;
    final ramp = Uint8List.fromList([
      for (var i = 0; i < w * w; i++) 255 * (i % w) ~/ (w - 1),
    ]);
    final f = screenFrames(code, delta: 6, picture: ramp);
    expect(f.residue, 0);
    expect(f.background, ramp);
    expect(() => screenFrames(code, picture: ramp), throwsArgumentError);
    expect(
      () => screenFrames(code, picture: Uint8List(9)),
      throwsArgumentError,
    );
  });

  test('exposure is shared between the frames by time on screen', () {
    expect(exposureInFirst(0, 1 / 60, 60, 0), closeTo(1, 1e-9));
    expect(exposureInFirst(1 / 60, 1 / 60, 60, 0), closeTo(0, 1e-9));
    expect(exposureInFirst(0.5 / 60, 1 / 60, 60, 0), closeTo(0.5, 1e-9));
    expect(exposureInFirst(0, 2 / 60, 60, 0.3), closeTo(0.5, 1e-9));
    expect(exposureInFirst(0, 0.5 / 60, 60, 0.5), closeTo(0, 1e-9));
    expect(exposureInFirst(-1 / 60, 1 / 120, 60, 0), closeTo(0, 1e-9));
  });
}
