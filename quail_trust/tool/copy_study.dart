import 'dart:io';
import 'dart:math';

import 'package:quail/quail.dart';
import 'package:quail_trust/quail_trust.dart';
import 'package:quail_trust/src/copy_simulation.dart';

const int _dots = 4;

String _range(List<double> v) =>
    '${v.reduce(min).toStringAsFixed(3)}-${v.reduce(max).toStringAsFixed(3)}';

/// Measures how copy detection scores separate originals from copies
/// (ADR 0079): a code printed at 4 printer dots a patch cell, then
/// photographed, or photocopied and photographed, 8 trials per capture
/// quality. Prints the range of `score` and of the plain correlation for
/// originals and copies. Argument: the copier's scan blur in dots (1).
void main(List<String> args) {
  final scanBlur = args.isEmpty ? 1 : int.parse(args.first);
  final secret = List<int>.generate(32, (i) => i * 7 + 3);
  final code = copyProtect('https://example.com/item/0001', secret);
  final r = code.rasterize(_dots);
  final digital = (px: r.gray, w: r.width, h: r.height);
  stdout.writeln(
    'version ${code.code.version}, ${code.side} cells across, '
    'scan blur $scanBlur',
  );
  for (final (blurDots, perCell, noise) in <(int, double, double)>[
    for (final b in [1, 2, 3])
      for (final p in <double>[4, 3, 2, 1.5, 1]) (b, p, 4),
    (2, 3, 12),
    (2, 2, 12),
  ]) {
    final checks = <bool, List<QrCopyCheck>>{true: [], false: []};
    for (var t = 0; t < 8; t++) {
      final random = Random(t);
      final printed = simulatePrint(digital, random);
      final copy = simulateCopy(printed, random, scanBlur: scanBlur);
      for (final (original, g) in [(true, printed), (false, copy)]) {
        final seen = simulateCamera(
          g,
          random,
          scale: perCell / _dots,
          blurDots: blurDots,
          noise: noise,
        );
        checks[original]!.add(
          checkCopy(
            FrameView(pixels: seen.px, width: seen.w, height: seen.h),
            secret,
          ),
        );
      }
    }
    List<double> of(bool o, double Function(QrCopyCheck) f) => [
      for (final c in checks[o]!)
        if (c.text != null) f(c),
    ];
    final unread = [
      ...checks[true]!,
      ...checks[false]!,
    ].where((c) => c.text == null);
    stdout.writeln(
      'blur $blurDots, $perCell px a cell, noise $noise: score originals '
      '${_range(of(true, (c) => c.score))}, copies '
      '${_range(of(false, (c) => c.score))}; correlation originals '
      '${_range(of(true, (c) => c.correlation))}, copies '
      '${_range(of(false, (c) => c.correlation))}; '
      'unread ${unread.length}',
    );
  }
}
