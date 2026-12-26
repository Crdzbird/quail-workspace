import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

import '../../helpers/core_setup.dart';

const String _text = 'https://example.com/screen/0053';

List<Uint8List> _film(QrScreenFrames f, QrScreenCamera cam, double hz) => [
  for (var k = 0; k < 6; k++) cam.capture(f, hz, k),
];

void main() {
  setUpAll(useCore);
  late final frames = screenFrames(
    const QrEncoder(options: EncodeOptions(ecc: EccLevel.high)).encode(_text),
  );

  test('a short exposure on a rolling shutter catches the code', () {
    const cam = QrScreenCamera(exposure: 1 / 2000, start: 0.004);
    final captures = _film(frames, cam, 90);
    expect(captures[0], isNot(captures[1]));
    expect(readScreenCode(captures, frames.width, frames.width), _text);
  });

  test('locked to the screen, single captures still read on grey', () {
    const cam = QrScreenCamera(exposure: 1 / 8000);
    final one = [cam.capture(frames, 60, 0)];
    expect(readScreenCode(one, frames.width, frames.width), _text);
  });

  test('an exposure as long as two refreshes sees only grey', () {
    const cam = QrScreenCamera(exposure: 2 / 120, noise: 0);
    final captures = _film(frames, cam, 120);
    expect(captures.first.toSet(), {128});
    expect(readScreenCode(captures, frames.width, frames.width), isNull);
  });

  test('the camera is deterministic for a seed', () {
    const a = QrScreenCamera(seed: 3);
    const b = QrScreenCamera(seed: 4);
    expect(a.capture(frames, 90, 2), a.capture(frames, 90, 2));
    expect(a.capture(frames, 90, 2), isNot(b.capture(frames, 90, 2)));
  });
}
