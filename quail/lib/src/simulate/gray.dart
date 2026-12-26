import 'dart:typed_data';

/// A grayscale image: `px` row after row, `w` by `h` pixels.
typedef Gray = ({Uint8List px, int w, int h});

/// [g] on a light canvas [margin] pixels larger on every side.
Gray padded(Gray g, int margin, {int fill = 255}) {
  final w = g.w + 2 * margin;
  final h = g.h + 2 * margin;
  final px = Uint8List(w * h)..fillRange(0, w * h, fill);
  for (var y = 0; y < g.h; y++) {
    px.setRange(
      (y + margin) * w + margin,
      (y + margin) * w + margin + g.w,
      g.px,
      y * g.w,
    );
  }
  return (px: px, w: w, h: h);
}

/// The pixel of [g] at ([x], [y]) with bilinear filtering, [fill] outside.
double sample(Gray g, double x, double y, {int fill = 255}) {
  final x0 = (x - 0.5).floor();
  final y0 = (y - 0.5).floor();
  final fx = x - 0.5 - x0;
  final fy = y - 0.5 - y0;
  int at(int i, int j) =>
      i < 0 || j < 0 || i >= g.w || j >= g.h ? fill : g.px[j * g.w + i];
  final top = at(x0, y0) * (1 - fx) + at(x0 + 1, y0) * fx;
  final bottom = at(x0, y0 + 1) * (1 - fx) + at(x0 + 1, y0 + 1) * fx;
  return top * (1 - fy) + bottom * fy;
}

/// [v] rounded into 0 to 255.
int clampByte(double v) => v < 0 ? 0 : (v > 255 ? 255 : v.round());
