int _byte(double v) => v < 0 ? 0 : (v > 255 ? 255 : v.round());

/// The colour of a module of a colour-layered code (ADR 0077) as
/// 0xFFRRGGBB: [first] sets the luma (BT.601 Y 60 dark, 210 light),
/// [second] the blue chroma (Cb -25 dark, +25 light) and [third] the
/// red chroma (Cr -25 dark, +25 light). Grey conversions that
/// weigh red, green and blue as BT.601 does see only the first layer.
int layerColor({
  required bool first,
  required bool second,
  required bool third,
}) {
  final y = first ? 60.0 : 210.0;
  final cb = second ? -25.0 : 25.0;
  final cr = third ? -25.0 : 25.0;
  final r = _byte(y + 1.402 * cr);
  final g = _byte(y - 0.344136 * cb - 0.714136 * cr);
  final b = _byte(y + 1.772 * cb);
  return 0xFF000000 | r << 16 | g << 8 | b;
}

/// The blue and red chroma (BT.601 Cb, Cr) of the colour [r], [g], [b].
(double, double) chromaOf(double r, double g, double b) => (
  -0.168736 * r - 0.331264 * g + 0.5 * b,
  0.5 * r - 0.418688 * g - 0.081312 * b,
);
