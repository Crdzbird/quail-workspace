import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quail_flutter/quail_flutter.dart';
import 'package:quail_flutter/src/scene/layer_path.dart';
import 'package:quail_flutter/src/scene/scene_key.dart';

int _p(List<int> sorted, int q) => sorted[(sorted.length - 1) * q ~/ 100];

String _text(int n) {
  final rng = Random(7);
  return String.fromCharCodes([
    for (var i = 0; i < n; i++) 65 + rng.nextInt(26),
  ]);
}

void _time(String name, void Function() body, int runs) {
  final micros = <int>[];
  for (var i = 0; i < runs; i++) {
    final watch = Stopwatch()..start();
    body();
    micros.add(watch.elapsedMicroseconds);
  }
  micros.sort();
  stdout.writeln('$name: p50 ${_p(micros, 50)} us, p95 ${_p(micros, 95)} us');
}

void main() {
  test('scene build, path creation and cache hit timings', () {
    const styles = {
      'squares': QrStyle(),
      'circles': QrStyle(data: ModuleStyle(shape: ModuleShape.circle)),
      'liquid': QrStyle(
        data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5),
      ),
    };
    for (final (label, n) in [('version ~10', 200), ('version ~38', 3000)]) {
      final data = _text(n);
      for (final MapEntry(key: name, value: style) in styles.entries) {
        _time(
          '$label $name buildScene',
          () => buildScene(data: data, style: style),
          40,
        );
        final geometry = QrRenderer(style: style)
            .geometry(const QrEncoder().encode(data));
        _time(
          '$label $name ui.Path only',
          () => geometry.layers.forEach(buildLayerPath),
          40,
        );
      }
      _time(
        '$label cache key (hit check)',
        () => sceneKey(
          data: data,
          options: const EncodeOptions(),
          style: const QrStyle(),
          logo: null,
          autoRaiseEcc: true,
        ),
        200,
      );
    }
  });
}
