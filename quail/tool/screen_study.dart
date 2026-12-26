import 'dart:io';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/screen/screen_step.dart';

const String _text = 'https://example.com/screen/0053';
const List<int> _per = [8000, 2000, 500, 250, 120, 60];

int _reads(QrScreenFrames f, double fps, double hz, double e, double noise) {
  var n = 0;
  for (final start in [0.0, 0.004, 0.009]) {
    final cam = QrScreenCamera(
      framesPerSecond: fps,
      exposure: e,
      start: start,
      noise: noise,
    );
    final caps = [for (var k = 0; k < 6; k++) cam.capture(f, hz, k)];
    n += readScreenCode(caps, f.width, f.width) == _text ? 1 : 0;
  }
  return n;
}

int _largest(int level) {
  var d = 1;
  while (d < 128 && screenStep(level, d).$3 < maxScreenSwing) {
    d++;
  }
  return d - 1;
}

/// Invisible screen codes in simulation (ADR 0086): `dart run
/// tool/screen_study.dart`. The largest delta the luminance swing limit
/// allows per background level; swing and visible residue per delta;
/// then reads out of 3 start phases, 6 captures each, of a level H code
/// at 4 pixels a module on grey 128, for each delta, camera and display
/// rate and exposure (sensor noise 2 levels, readout 20 ms); then noise;
/// then a picture background.
void main() {
  final code = const QrEncoder(options: EncodeOptions(ecc: EccLevel.high))
      .encode(_text);
  stdout.writeln('version ${code.version} ${code.ecc.name}');
  for (final level in [16, 64, 128, 192, 240]) {
    stdout.writeln('level $level: largest delta ${_largest(level)}');
  }
  for (final delta in [2, 4, 6, 8, 10, 12]) {
    final f = screenFrames(code, delta: delta);
    stdout.writeln(
      'delta $delta: levels ${screenLevels(128, delta)}, swing '
      '${f.swing.toStringAsFixed(4)}, residue ${f.residue}',
    );
  }
  stdout.writeln('exposures, 1 over: ${_per.join(' ')}');
  for (final delta in [4, 8, 12]) {
    final f = screenFrames(code, delta: delta);
    for (final (fps, hz) in [
      (30.0, 60.0),
      (29.97, 60.0),
      (30.0, 90.0),
      (30.0, 120.0),
      (30.0, 144.0),
      (60.0, 60.0),
      (60.0, 120.0),
    ]) {
      final row = [for (final p in _per) _reads(f, fps, hz, 1 / p, 2)];
      stdout.writeln('delta $delta, camera $fps, screen $hz: ${row.join(' ')}');
    }
  }
  final eight = screenFrames(code);
  for (final noise in <double>[0, 2, 4, 8]) {
    final row = [
      for (final p in _per.take(4)) _reads(eight, 30, 90, 1 / p, noise),
    ];
    stdout.writeln('delta 8, 30 on 90, noise $noise: ${row.join(' ')}');
  }
  final w = eight.width;
  final ramp = Uint8List.fromList([
    for (var i = 0; i < w * w; i++) 255 * (i % w) ~/ (w - 1),
  ]);
  for (final delta in [4, 6]) {
    final pic = screenFrames(code, delta: delta, picture: ramp);
    final row = [for (final p in _per.take(4)) _reads(pic, 30, 90, 1 / p, 2)];
    final under = [
      for (var i = 0; i < w * w; i++)
        if (pic.first[i] != pic.second[i]) ramp[i],
    ]..sort();
    stdout.writeln(
      'ramp 0 to 255, code over ${under.first} to ${under.last}, '
      'delta $delta: swing ${pic.swing.toStringAsFixed(4)}, '
      'residue ${pic.residue}, reads ${row.join(' ')}',
    );
  }
}
