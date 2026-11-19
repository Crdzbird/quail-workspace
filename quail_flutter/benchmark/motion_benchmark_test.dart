import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/motion/module_shaders.dart';
import 'package:quail_flutter/src/motion/transition_builder.dart';
import 'package:quail_flutter/src/motion/transition_painting.dart';

int _p(List<int> sorted, int q) => sorted[(sorted.length - 1) * q ~/ 100];

String _text(int n, int seed) {
  final rng = Random(seed);
  return String.fromCharCodes([
    for (var i = 0; i < n; i++) 65 + rng.nextInt(26),
  ]);
}

String _time(void Function(int run) body, int runs) {
  final micros = <int>[];
  for (var i = 0; i < runs; i++) {
    final watch = Stopwatch()..start();
    body(i);
    micros.add(watch.elapsedMicroseconds);
  }
  micros.sort();
  return 'p50 ${_p(micros, 50)} us, p95 ${_p(micros, 95)} us';
}

void main() {
  testWidgets('transition setup and per-frame paint recording', (tester) async {
    moduleShaderKey = 'shaders/quail_modules.frag';
    await tester.runAsync(loadModuleProgram);
    const styles = {
      'squares': QrStyle(),
      'liquid': QrStyle(
        data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
      ),
    };
    for (final (label, n) in [('version ~10', 200), ('version ~38', 2000)]) {
      for (final MapEntry(key: name, value: style) in styles.entries) {
        final from = buildScene(data: _text(n, 1), style: style);
        final to = buildScene(data: _text(n, 2), style: style);
        final setup = _time((_) {
          buildTransition(
            from: from,
            to: to,
            fromBrushes: const QuailBrushes(),
            toBrushes: const QuailBrushes(),
            effect: QrModuleEffect.ripple,
          ).dispose();
        }, 30);
        final tr = buildTransition(
          from: from,
          to: to,
          fromBrushes: const QuailBrushes(),
          toBrushes: const QuailBrushes(),
          effect: QrModuleEffect.ripple,
        )..prepare(moduleProgram);
        final frame = _time((i) {
          final recorder = PictureRecorder();
          paintTransition(
            Canvas(recorder),
            const Size(360, 360),
            tr,
            (i % 100) / 100,
            3,
            null,
          );
          recorder.endRecording().dispose();
        }, 300);
        tr.dispose();
        stdout
          ..writeln('$label $name transition setup: $setup')
          ..writeln('$label $name paint recording per frame: $frame');
      }
    }
  });
}
