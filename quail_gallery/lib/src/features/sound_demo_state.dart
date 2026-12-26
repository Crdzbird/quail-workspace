import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/sound_demo.dart';
import 'package:quail_gallery/src/features/wave_painter.dart';

const String _text = 'https://pub.dev/packages/quail';

const QrSoundRoom _room = QrSoundRoom(
  speed: 1.03,
  delay: 0.4,
  echoes: 24,
  reverb: 0.25,
  snr: -5,
  seed: 3,
);

/// State of [SoundDemo].
final class SoundDemoState extends State<SoundDemo> {
  final QrSoundTwin _twin = QrSoundTwin.of(utf8.encode(_text));
  Float32List? _recording;
  String? _result;

  void _record() {
    final recording = _room.record(_twin.samples, _twin.sampleRate);
    final r = readSoundTwin(recording, sampleRate: _twin.sampleRate);
    setState(() {
      _recording = recording;
      _result = r == null
          ? 'not decoded'
          : 'decoded "${r.text}", played at ${r.speed.toStringAsFixed(3)} '
                'times the speed, ${r.corrected} bytes corrected';
    });
  }

  Widget _wave(String label, Float32List samples, Color color) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label),
      SizedBox(
        width: 480,
        height: 72,
        child: CustomPaint(painter: WavePainter(samples, color)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _wave(
        '${_twin.duration.inMilliseconds} ms, ${_twin.wav().length} bytes '
        'of WAV, ${_twin.bitsPerSecond.toStringAsFixed(0)} bit/s',
        _twin.samples,
        Colors.indigo,
      ),
      const SizedBox(height: 8),
      switch ((_recording, _result)) {
        (final rec?, final r?) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _wave(
              'recorded 3% fast, 0.4 s late, with echo and noise 5 dB '
              'above the sound',
              rec,
              Colors.blueGrey,
            ),
            Text(r),
          ],
        ),
        _ => TextButton(
          onPressed: _record,
          child: const Text('Decode a simulated noisy recording'),
        ),
      },
    ],
  );
}
