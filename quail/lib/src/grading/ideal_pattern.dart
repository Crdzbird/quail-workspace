/// The colour a function module must have in a symbol of [n] modules:
/// true for dark, false for light, null for modules that are not finder,
/// separator or timing modules (ISO/IEC 18004:2015 6.3).
bool? idealPattern(int x, int y, int n) {
  for (final (ox, oy) in [(0, 0), (n - 7, 0), (0, n - 7)]) {
    final (lx, ly) = (x - ox, y - oy);
    if (lx >= -1 && lx <= 7 && ly >= -1 && ly <= 7) {
      final d = [
        (lx - 3).abs(),
        (ly - 3).abs(),
      ].reduce((a, b) => a > b ? a : b);
      return d <= 3 && d != 2;
    }
  }
  if (y == 6 && x >= 8 && x <= n - 9) {
    return x.isEven;
  }
  if (x == 6 && y >= 8 && y <= n - 9) {
    return y.isEven;
  }
  return null;
}
