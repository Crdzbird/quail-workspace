import 'dart:typed_data';

import 'package:quail/src/reference/qr_code.dart';
import 'package:quail/src/screen/qr_screen_frames.dart';
import 'package:quail/src/screen/screen_levels.dart';

/// The two frames of an invisible screen code for [code] (ADR 0086),
/// [scale] pixels a module with a [quietZone] of modules: light modules
/// show the background in both, dark ones `screenLevels` of it, [delta]
/// levels off in the first frame and the balancing level in the second.
/// The background is the flat grey [level], or [picture], grey pixels of
/// the same size. Throws an [ArgumentError] when a pixel would swing by
/// `maxScreenSwing` or more, or [picture] has the wrong size.
QrScreenFrames screenFrames(
  QrCode code, {
  int scale = 4,
  int quietZone = 4,
  int level = 128,
  int delta = 8,
  Uint8List? picture,
}) {
  final width = (code.size + 2 * quietZone) * scale;
  if (picture != null && picture.length != width * width) {
    throw ArgumentError.value(picture.length, 'picture', 'is not $width^2');
  }
  final ground =
      picture ?? (Uint8List(width * width)..fillRange(0, width * width, level));
  final first = Uint8List.fromList(ground);
  final second = Uint8List.fromList(ground);
  for (var y = 0; y < width; y++) {
    final my = y ~/ scale - quietZone;
    for (var x = 0; x < width; x++) {
      final mx = x ~/ scale - quietZone;
      final inside = mx >= 0 && my >= 0 && mx < code.size && my < code.size;
      if (inside && code.isDark(mx, my)) {
        final (a, b) = screenLevels(ground[y * width + x], delta);
        first[y * width + x] = a;
        second[y * width + x] = b;
      }
    }
  }
  return QrScreenFrames(
    first: first,
    second: second,
    background: ground,
    width: width,
  );
}
