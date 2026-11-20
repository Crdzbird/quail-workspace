/// The margin of [value] from 0 (at or past [fail]) through 500 (at
/// [warn]) to 1000 (at [ideal]), as the core computes it; short of
/// [fail] it is at least 1. The check is
/// lower-is-better when [ideal] is below [fail].
int scanMargin(double value, double ideal, double warn, double fail) {
  final sign = ideal > fail ? -1.0 : 1.0;
  final v = value * sign;
  final i = ideal * sign;
  final w = warn * sign;
  final f = fail * sign;
  if (v <= i) {
    return 1000;
  }
  if (v <= w) {
    return (500 + 500 * (w - v) / (w - i)).floor();
  }
  if (v < f) {
    final m = (500 * (f - v) / (f - w)).floor();
    return m < 1 ? 1 : m;
  }
  return 0;
}
