import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:quail/quail.dart';

final QrSoundTwin _twin = QrSoundTwin.of(
  utf8.encode('https://pub.dev/packages/quail'),
);

String _drr(double reverb) {
  final clean = const QrSoundRoom().record(_twin.samples, 44100);
  var (direct, echo) = (0.0, 0.0);
  for (var seed = 1; seed <= 20; seed++) {
    final room = QrSoundRoom(echoes: 24, reverb: reverb, seed: seed);
    final wet = room.record(_twin.samples, 44100);
    for (var i = 0; i < wet.length; i++) {
      final d = i < clean.length ? clean[i] : 0.0;
      (direct, echo) = (direct + d * d, echo + (wet[i] - d) * (wet[i] - d));
    }
  }
  return (10 * log(direct / echo) / ln10).toStringAsFixed(1);
}

String _rate(QrSoundRoom Function(int seed) room, {int runs = 20}) {
  var ok = 0;
  for (var seed = 1; seed <= runs; seed++) {
    final heard = readSoundTwin(
      room(seed).record(_twin.samples, _twin.sampleRate),
    );
    ok += heard?.text == 'https://pub.dev/packages/quail' ? 1 : 0;
  }
  return '$ok/$runs';
}

void main() {
  stdout.writeln('| Payload bytes | Parity | Seconds | Payload bit/s |');
  for (final n in [1, 10, 30, 60, 100, 167]) {
    final t = QrSoundTwin.of(List.filled(n, 65));
    final s = t.samples.length / t.sampleRate;
    stdout.writeln(
      '| $n | ${t.parity} | ${s.toStringAsFixed(2)} | '
      '${t.bitsPerSecond.toStringAsFixed(1)} |',
    );
  }
  stdout.writeln('\nNoise, 20 seeds each (SNR dB: decoded)');
  for (final snr in [-5, -8, -10, -12, -14, -16, -18]) {
    stdout.writeln(
      '$snr: ${_rate((s) => QrSoundRoom(snr: snr.toDouble(), seed: s))}',
    );
  }
  stdout.writeln('\nSpeed, clean');
  for (final speed in [0.93, 0.94, 0.95, 0.97, 1.03, 1.05, 1.06, 1.07]) {
    stdout.writeln(
      '$speed: ${_rate((s) => QrSoundRoom(speed: speed), runs: 1)}',
    );
  }
  stdout.writeln('\nEcho, 24 reflections, 20 seeds (reverb s: decoded)');
  for (final reverb in [0.2, 0.4, 0.6, 0.8, 1.0, 1.5]) {
    stdout.writeln(
      '$reverb: '
      '${_rate((s) => QrSoundRoom(echoes: 24, reverb: reverb, seed: s))}, '
      'direct to reflected ${_drr(reverb)} dB',
    );
  }
  stdout.writeln(
    '\nDelay up to 2 s, speed 0.96 to 1.04, 24 reflections '
    'over 0.4 s, by SNR',
  );
  for (final snr in [10, 5, 0, -5]) {
    final r = _rate(
      (s) => QrSoundRoom(
        speed: 0.96 + (s % 9) * 0.01,
        delay: s * 0.1,
        echoes: 24,
        reverb: 0.4,
        snr: snr.toDouble(),
        seed: s,
      ),
    );
    stdout.writeln('$snr: $r');
  }
  final watch = Stopwatch()..start();
  const room = QrSoundRoom(delay: 0.5, snr: 0, echoes: 24);
  final recording = room.record(_twin.samples, _twin.sampleRate);
  for (var i = 0; i < 10; i++) {
    readSoundTwin(recording);
  }
  stdout.writeln(
    '\nDecode of a ${(recording.length / 44100).toStringAsFixed(2)} s '
    'recording: ${watch.elapsedMilliseconds / 10} ms',
  );
}
