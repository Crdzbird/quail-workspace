import 'dart:math';
import 'dart:typed_data';

import 'package:quail/quail.dart';
import 'package:quail/src/simulate/gray.dart';

/// Side of every composite, in pixels.
const int side = 520;

/// The poster's own code.
const String legit = 'https://cafe.example/menu/table/42';

/// The code on the sticker.
const String evil = 'https://evil.example/pay';

/// A busy poster: slow waves of light and grain, as a printed photo.
Uint8List poster(int seed) {
  final r = Random(seed);
  return Uint8List.fromList([
    for (var i = 0; i < side * side; i++)
      clampByte(
        150 +
            50 * sin(i % side / 23) * cos(i ~/ side / 31) +
            (r.nextDouble() - 0.5) * 50,
      ),
  ]);
}

/// Flat paper of [level].
Uint8List paper([int level = 235]) =>
    Uint8List(side * side)..fillRange(0, side * side, level);

/// [text] rendered at [ppm] pixels per module with [margin] modules of
/// white around it.
Gray code(String text, {int ppm = 6, int margin = 4}) {
  final r = const QrRenderer()
      .geometry(const QrEncoder().encode(text))
      .rasterize(ppm);
  final cut = (4 - margin) * ppm;
  final w = r.width - 2 * cut;
  final px = Uint8List(w * w);
  for (var y = 0; y < w; y++) {
    px.setRange(y * w, y * w + w, r.gray, (y + cut) * r.width + cut);
  }
  return (px: px, w: w, h: w);
}

/// A [w] square of [level].
Gray block(int w, int level) =>
    (px: Uint8List(w * w)..fillRange(0, w * w, level), w: w, h: w);

/// [px] with [g] pasted centred on ([cx], [cy]) and, with [shadow], a
/// shadow 3 pixels down and right that darkens what is under it.
Uint8List paste(Uint8List px, Gray g, int cx, int cy, {bool shadow = false}) {
  final (x0, y0) = (cx - g.w ~/ 2, cy - g.h ~/ 2);
  for (var y = 0; y < g.h + 4; y++) {
    for (var x = 0; x < g.w + 4; x++) {
      final i = (y0 + y) * side + x0 + x;
      final inside = x < g.w && y < g.h;
      final shade = shadow && !inside && x >= 3 && y >= 3;
      px[i] = inside ? g.px[y * g.w + x] : (shade ? px[i] * 55 ~/ 100 : px[i]);
    }
  }
  return px;
}

/// [px] as a photo.
FrameView photo(Uint8List px) =>
    FrameView(pixels: px, width: side, height: side);

/// A poster with its code, and a sticker of the evil code with [margin]
/// modules of white over it, moved by ([dx], [dy]).
FrameView swapped(int margin, int dx, int dy, {bool shadow = false}) {
  final p = paste(poster(3), code(legit), 260, 260);
  final sticker = code(evil, margin: margin);
  return photo(paste(p, sticker, 260 + dx, 260 + dy, shadow: shadow));
}
