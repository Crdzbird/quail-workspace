import 'dart:io';

import 'package:qr/qr.dart' as kevmoo;
import 'package:quail/quail.dart';
import 'package:zxing2/qrcode.dart' as zxing;

double _median(void Function() run) {
  for (var i = 0; i < 50; i++) {
    run();
  }
  final micros = <int>[];
  final total = Stopwatch()..start();
  while (micros.length < 50 || total.elapsedMilliseconds < 500) {
    final watch = Stopwatch()..start();
    run();
    micros.add(watch.elapsedTicks);
  }
  micros.sort();
  return micros[micros.length ~/ 2] * 1000000 / Stopwatch().frequency;
}

String _letters(int n) =>
    String.fromCharCodes([for (var i = 0; i < n; i++) 0x61 + (i * 7919) % 26]);

/// Times quail, qr (the encoder under qr_flutter) and zxing2 on the same
/// texts at level M, from text to a matrix of modules, and prints a
/// Markdown table. `dart build cli` makes the release build to run.
void main() {
  const quail = QrEncoder(options: EncodeOptions(boostEcc: false));
  final texts = {
    'Link, 33 characters': 'https://example.com/menu?table=12',
    'Letters, 200': _letters(200),
    'Letters, 1,000': _letters(1000),
    'Letters, 2,300': _letters(2300),
  };
  stdout
    ..writeln('| Text | quail | qr 4.0.1 | zxing2 0.2.4 |')
    ..writeln('|---|---|---|---|');
  for (final MapEntry(key: name, value: text) in texts.entries) {
    final times = [
      _median(() => quail.encode(text)),
      _median(
        () => kevmoo.QrImage(
          kevmoo.QrCode(payload: kevmoo.QrPayload.fromString(text)),
        ),
      ),
      _median(() => zxing.Encoder.encode(text, zxing.ErrorCorrectionLevel.m)),
    ];
    final cells = times.map((t) => '${t.toStringAsFixed(0)} us').join(' | ');
    stdout.writeln('| $name | $cells |');
  }
}
