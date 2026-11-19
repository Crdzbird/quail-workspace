import 'dart:io';
import 'dart:math';

import 'package:quail/src/reference/ecc_level.dart';
import 'package:quail/src/reference/encode_options.dart';
import 'package:quail/src/reference/reference_encoder.dart';

/// Times the pure-Dart reference encoder on the Dart VM:
/// `dart run tool/bench_reference.dart`.
void main() {
  final rng = Random(42);
  List<int> bytes(int n) => [for (var i = 0; i < n; i++) rng.nextInt(256)];
  void run(String name, List<int> payload, EncodeOptions o, int runs) {
    final micros = <int>[];
    for (var i = 0; i < runs; i++) {
      final watch = Stopwatch()..start();
      encodeBinary(payload, o);
      micros.add(watch.elapsedMicroseconds);
    }
    micros.sort();
    final p50 = micros[(runs - 1) ~/ 2];
    final p95 = micros[((runs - 1) * 95) ~/ 100];
    stdout.writeln('$name runs $runs p50 $p50 us p95 $p95 us');
  }

  run('1-M short URL', bytes(14), const EncodeOptions(), 2000);
  run(
    '10-H full',
    bytes(119),
    const EncodeOptions(
      ecc: EccLevel.high,
      minVersion: 10,
      maxVersion: 10,
      boostEcc: false,
    ),
    1000,
  );
  run(
    '40-L full',
    bytes(2953),
    const EncodeOptions(ecc: EccLevel.low, minVersion: 40, boostEcc: false),
    50,
  );
}
