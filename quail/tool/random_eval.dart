import 'dart:io';

import 'package:quail/quail.dart';

const List<String> _payloads = [
  'https://example.com/',
  'https://example.com/products/2026/random-looks?campaign=autumn&id=1234',
  'WIFI:T:WPA;S:quail-lab;P:correct horse battery staple;;',
  'Hello, quail!',
  'mailto:hello@example.com?subject=Random%20looks',
];

/// Rolls looks for 1000 seeds in each safety mode, half with a logo, and
/// reads every code back through the core rasterizer and reader:
/// `dart run tool/random_eval.dart` (ADR 0027).
void main() {
  for (final safety in QrRandomSafety.values) {
    final randomizer = QrRandomizer(options: QrRandomOptions(safety: safety));
    final rerolls = <int, int>{};
    var good = 0;
    var reads = 0;
    var wrong = 0;
    var ms = 0;
    var patterned = 0;
    var patternedReads = 0;
    for (var seed = 0; seed < 1000; seed++) {
      final data = _payloads[seed % _payloads.length];
      final watch = Stopwatch()..start();
      final look = randomizer.look(data, seed: seed * 7919, logo: seed.isOdd);
      ms += watch.elapsedMilliseconds;
      final moved = [
        for (var i = 0; i < QrRandomizer.tries; i++)
          if (QrRandomizer.retrySeed(seed * 7919, i) == look.seed) i,
      ].first;
      rerolls[moved] = (rerolls[moved] ?? 0) + 1;
      good += look.inside && look.report.verdict == QrScanVerdict.ok ? 1 : 0;
      final code = QrEncoder(options: look.encodeOptions).encode(data);
      final logo = look.logo;
      final hidden = logo == null ? null : solveLogo(code, logo);
      final g = QrRenderer(style: look.style).geometry(
        code,
        hidden: hidden != null && hidden.fits ? hidden.hidden : null,
      );
      final v = const QrVerifier().verifyText(g, data);
      reads += v.matches ? 1 : 0;
      final hasPattern = look.style.pattern != null;
      patterned += hasPattern ? 1 : 0;
      patternedReads += hasPattern && v.matches ? 1 : 0;
      wrong += v.read && !v.matches ? 1 : 0;
    }
    final keys = rerolls.keys.toList()..sort();
    stdout
      ..writeln(
        '${safety.name}: inside and ok $good / 1000, read back $reads, '
        'wrong payloads $wrong, mean ${ms / 1000} ms per look',
      )
      ..writeln('  with a pattern $patterned, read back $patternedReads')
      ..writeln(
        '  re-rolls: ${[for (final k in keys) '$k: ${rerolls[k]}'].join(', ')}',
      );
  }
}
