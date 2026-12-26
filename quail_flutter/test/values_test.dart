import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';

double _zero() => 0.0 * DateTime.now().millisecond;

void main() {
  test('brushes compare by value', () {
    final pairs = <(QrBrush, QrBrush, QrBrush)>[
      (
        SolidBrush(Color.fromARGB(255, 0, 0, _zero().toInt())),
        const SolidBrush(Color(0xFF000000)),
        const SolidBrush(Color(0xFF000001)),
      ),
      (
        LinearGradientBrush(
          colors: const [Color(0xFF000000)],
          stops: [_zero()],
        ),
        const LinearGradientBrush(colors: [Color(0xFF000000)], stops: [0]),
        const LinearGradientBrush(colors: [Color(0xFF000000)]),
      ),
      (
        RadialGradientBrush(
          colors: const [Color(0xFF000000)],
          radius: 0.5 + _zero(),
        ),
        const RadialGradientBrush(colors: [Color(0xFF000000)]),
        const RadialGradientBrush(colors: [Color(0xFF000000)], radius: 0.4),
      ),
      (
        SweepGradientBrush(
          colors: const [Color(0xFF000000)],
          startAngle: _zero(),
        ),
        const SweepGradientBrush(colors: [Color(0xFF000000)]),
        const SweepGradientBrush(colors: [Color(0xFF000000)], endAngle: 1),
      ),
    ];
    for (final (a, b, c) in pairs) {
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a == c, isFalse);
    }
  });

  test('brush sets and backgrounds compare by value', () {
    final a = QuailBrushes(
      fills: {
        LayerRole.finderBall: SolidBrush(Color(0xFF00FF00 + _zero().toInt())),
      },
    );
    const b = QuailBrushes(
      fills: {LayerRole.finderBall: SolidBrush(Color(0xFF00FF00))},
    );
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == const QuailBrushes(), isFalse);
    final bg = QuailBackground(opacity: 1 + _zero(), fit: BoxFit.contain);
    expect(bg, const QuailBackground(fit: BoxFit.contain));
    expect(bg.hashCode, const QuailBackground(fit: BoxFit.contain).hashCode);
  });

  test('QuailPainter paints a whole scene on its own canvas', () async {
    final scene = buildScene(data: 'painter');
    final painter = QuailPainter(
      scene: scene,
      brushes: const QuailBrushes(),
      background: const QuailBackground(),
    );
    final recorder = PictureRecorder();
    painter.paint(Canvas(recorder), const Size(100, 100));
    final image = await recorder.endRecording().toImage(100, 100);
    final bytes = (await image.toByteData())!.buffer.asUint8List();
    expect(bytes.where((b) => b == 0).length, greaterThan(1000));
    expect(painter.shouldRepaint(painter), isFalse);
    final other = QuailPainter(
      scene: scene,
      brushes: const QuailBrushes(),
      background: const QuailBackground(),
      veil: 0.5,
    );
    expect(other.shouldRepaint(painter), isTrue);
  });
}
