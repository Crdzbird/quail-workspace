import 'dart:math';

double _ln(double x) {
  var e = 0;
  var m = x;
  while (m > 2) {
    m /= 2;
    e++;
  }
  while (m < 1) {
    m *= 2;
    e--;
  }
  final t = (m - 1) / (m + 1);
  final t2 = t * t;
  var term = t;
  var sum = 0.0;
  for (var k = 1; k < 60; k += 2) {
    sum += term / k;
    term *= t2;
  }
  return 2 * sum + e * 0.6931471805599453;
}

/// The cumulative robust soliton distribution of M. Luby's LT codes for
/// [k] blocks (ADR 0076): entry d - 1 is the chance of a degree of d or
/// less. [c] and [delta] set the spike. Uses only arithmetic that every
/// platform rounds the same way, so senders and receivers agree.
List<double> solitonCdf(int k, {double c = 0.1, double delta = 0.05}) {
  final r = c * _ln(k / delta) * sqrt(k);
  final spike = r <= 0 ? k : (k / r).floor().clamp(1, k);
  final mu = List<double>.filled(k, 0);
  for (var d = 1; d <= k; d++) {
    final rho = d == 1 ? 1 / k : 1 / (d * (d - 1));
    final tau = d < spike
        ? r / (d * k)
        : (d == spike && r > delta ? r * _ln(r / delta) / k : 0.0);
    mu[d - 1] = rho + tau;
  }
  final z = mu.reduce((a, b) => a + b);
  var sum = 0.0;
  return [for (final p in mu) sum += p / z]..[k - 1] = 1;
}
