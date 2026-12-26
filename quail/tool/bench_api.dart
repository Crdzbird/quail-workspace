import 'dart:io';
import 'dart:math';

import 'package:quail/quail.dart';

/// Times the public Dart API (FFI) synchronously and on isolates:
/// `dart run tool/bench_api.dart`.
Future<void> main() async {
  final rng = Random(42);
  String text(int n) => String.fromCharCodes([
    for (var i = 0; i < n; i++) 0x41 + rng.nextInt(26),
  ]);
  int p(List<int> sorted, int q) => sorted[(sorted.length - 1) * q ~/ 100];
  Future<void> run(String name, Future<void> Function() body, int runs) async {
    final micros = <int>[];
    for (var i = 0; i < runs; i++) {
      final watch = Stopwatch()..start();
      await body();
      micros.add(watch.elapsedMicroseconds);
    }
    micros.sort();
    stdout.writeln('$name: p50 ${p(micros, 50)} us, p95 ${p(micros, 95)} us');
  }

  const liquid = QrRenderer(
    style: QrStyle(data: ModuleStyle(shape: ModuleShape.liquid, radius: 0.5)),
  );
  for (final (label, n) in [('150 characters', 150), ('version 40', 3000)]) {
    final payload = text(n);
    final code = const QrEncoder().encode(payload);
    stdout.writeln('$label (actual ${code.version})');
    await run(
      '  encode sync',
      () async => const QrEncoder().encode(payload),
      300,
    );
    await run(
      '  encode isolate',
      () => const QrEncoder().encodeInBackground(payload),
      100,
    );
    await run('  geometry sync', () async => liquid.geometry(code), 300);
    await run(
      '  geometry isolate',
      () => liquid.geometryInBackground(code),
      100,
    );
    final geometry = liquid.geometry(code);
    await run('  svg sync', () async => geometry.toSvg(), 300);
  }
}
