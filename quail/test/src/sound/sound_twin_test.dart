import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:test/test.dart';

const String _url = 'https://pub.dev/packages/quail';

void main() {
  final twin = QrSoundTwin.of(utf8.encode(_url));

  String? heard(QrSoundRoom room, [QrSoundTwin? t]) {
    final sound = t ?? twin;
    final recording = room.record(sound.samples, sound.sampleRate);
    return readSoundTwin(recording, sampleRate: sound.sampleRate)?.text;
  }

  test('the clean sound and its WAV file decode', () {
    expect(twin.parity, 16);
    expect(twin.duration.inMilliseconds, 1490);
    expect(twin.bitsPerSecond, closeTo(161.1, 0.1));
    final reading = readSoundTwin(twin.samples)!;
    expect((reading.text, reading.corrected, reading.speed), (_url, 0, 1.0));
    final wav = twin.wav();
    expect(ascii.decode(wav.sublist(0, 4)), 'RIFF');
    expect(wav.length, 44 + 2 * twin.samples.length);
    final back = wavSamples(wav);
    expect(back.sampleRate, 44100);
    expect(readSoundTwin(back.samples)!.bytes, utf8.encode(_url));
  });

  test('noise 8 dB stronger than the sound', () {
    for (var seed = 1; seed <= 3; seed++) {
      expect(heard(QrSoundRoom(snr: -8, seed: seed)), _url);
    }
  });

  test('room echo', () {
    for (var seed = 1; seed <= 3; seed++) {
      expect(heard(QrSoundRoom(echoes: 24, reverb: 0.2, seed: seed)), _url);
    }
  });

  test('played 3% slow and 5% fast', () {
    for (final speed in [0.97, 1.05]) {
      final room = QrSoundRoom(speed: speed);
      final r = readSoundTwin(room.record(twin.samples, 44100))!;
      expect(r.text, _url);
      expect(r.speed, closeTo(speed, 0.001));
    }
  });

  test('a delayed start in a noisy, echoing room at 48 kHz', () {
    final t = QrSoundTwin.of(utf8.encode('Room 214'), sampleRate: 48000);
    const room = QrSoundRoom(
      delay: 0.83,
      speed: 1.02,
      echoes: 12,
      reverb: 0.25,
      snr: 0,
    );
    expect(heard(room, t), 'Room 214');
  });

  test('silence, noise and oversized payloads', () {
    expect(readSoundTwin(Float32List(44100)), isNull);
    final random = Random(5);
    final noise = [for (var i = 0; i < 88200; i++) random.nextDouble() - 0.5];
    expect(readSoundTwin(noise), isNull);
    expect(QrSoundTwin.of(List.filled(QrSoundTwin.maxBytes, 1)).parity, 86);
    expect(
      () => QrSoundTwin.of(List.filled(QrSoundTwin.maxBytes + 1, 1)),
      throwsArgumentError,
    );
    expect(() => QrSoundTwin.of(const []), throwsArgumentError);
  });
}
