import 'package:material_ui/material_ui.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_gallery/src/features/screen_demo.dart';

const String _text = 'https://pub.dev/packages/quail';

String _film(QrScreenFrames frames, double hz, int perSecond) {
  final camera = QrScreenCamera(exposure: 1 / perSecond, start: 0.004);
  final captures = [for (var k = 0; k < 6; k++) camera.capture(frames, hz, k)];
  return readScreenCode(captures, frames.width, frames.width) ?? 'nothing';
}

/// State of [ScreenDemo].
final class ScreenDemoState extends State<ScreenDemo> {
  final QrCode _code = const QrEncoder(
    options: EncodeOptions(ecc: EccLevel.high),
  ).encode(_text);
  bool _flickering = false;
  List<String>? _lines;

  void _simulate() {
    final frames = screenFrames(_code);
    setState(
      () => _lines = [
        'People see flat grey: ${frames.residue} levels of residue.',
        'Camera, 1/2000 s on a 90 Hz screen, reads: ${_film(frames, 90, 2000)}',
        'Camera, 1/60 s on a 120 Hz screen, reads: ${_film(frames, 120, 60)}',
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      SizedBox.square(
        dimension: 200,
        child: QuailScreenCode(code: _code, flickering: _flickering),
      ),
      SizedBox(
        width: 340,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Simulated only. Started, it alternates two frames at the '
              'display rate and may flicker visibly; avoid it if flicker '
              'affects you. It stays steady below 80 frames a second.',
            ),
            OutlinedButton(
              onPressed: () => setState(() => _flickering = !_flickering),
              child: Text(_flickering ? 'Stop flicker' : 'Start flicker'),
            ),
            switch (_lines) {
              final lines? => Text(lines.join('\n')),
              null => TextButton(
                onPressed: _simulate,
                child: const Text('Simulate a camera'),
              ),
            },
          ],
        ),
      ),
    ],
  );
}
