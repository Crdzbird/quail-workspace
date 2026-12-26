import 'dart:math';
import 'dart:typed_data';

import 'package:quail/src/overlay/overlay_patterns.dart';
import 'package:quail/src/overlay/qr_overlay_code.dart';
import 'package:quail/src/reference/qr_code.dart';

/// [code] split into two overlay shares by visual cryptography
/// (ADR 0085), after Naor and Shamir: every module of the code and of a
/// [quietZone] around it becomes 2 by 2 subpixels, two of them black. The
/// first share takes a pattern from [random] (`Random.secure` by
/// default); the second repeats it on light modules and takes its
/// complement on dark ones. Each share alone is uniform noise; stacked,
/// dark modules turn fully black and light ones stay half black.
QrOverlayCode overlayCode(QrCode code, {int quietZone = 4, Random? random}) {
  final source = random ?? Random.secure();
  final cells = code.size + 2 * quietZone;
  final first = Uint8List(cells * cells);
  final second = Uint8List(cells * cells);
  for (var y = 0; y < cells; y++) {
    for (var x = 0; x < cells; x++) {
      final (mx, my) = (x - quietZone, y - quietZone);
      final inside = mx >= 0 && my >= 0 && mx < code.size && my < code.size;
      final dark = inside && code.isDark(mx, my);
      final p = overlayPatterns[source.nextInt(overlayPatterns.length)];
      first[y * cells + x] = p;
      second[y * cells + x] = dark ? 15 ^ p : p;
    }
  }
  return QrOverlayCode(
    code: code,
    quietZone: quietZone,
    first: first,
    second: second,
  );
}
