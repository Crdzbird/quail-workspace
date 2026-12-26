double _firstUpTo(double u) {
  final pairs = (u / 2).floorToDouble();
  final rest = u - 2 * pairs;
  return pairs + (rest < 1 ? rest : 1);
}

/// The share of an exposure from [start] lasting [exposure] seconds that
/// a screen row spends on the first frame (ADR 0086), when the screen
/// shows the first frame on even refreshes and the second on odd ones,
/// [refreshRate] a second, and updates the row [rowShare] (0 top, 1
/// bottom) of a refresh after the refresh begins.
double exposureInFirst(
  double start,
  double exposure,
  double refreshRate,
  double rowShare,
) {
  final u0 = start * refreshRate - rowShare;
  final u1 = (start + exposure) * refreshRate - rowShare;
  return (_firstUpTo(u1) - _firstUpTo(u0)) / (u1 - u0);
}
