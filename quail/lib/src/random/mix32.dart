/// A seeded 32-bit generator (ADR 0027): a counter stepped by the golden
/// ratio and passed through the murmur3 finalizer. Products are split
/// into 16-bit halves, so every step is exact on the VM, dart2js and
/// dart2wasm and a seed gives the same numbers everywhere, unlike
/// `dart:math` `Random`.
final class Mix32 {
  /// Starts a sequence from [seed]; every integer seed is valid.
  factory(int seed) => Mix32._(_finalize(seed & _mask));

  new _(this._state);

  static const int _mask = 0xFFFFFFFF;

  int _state;

  static int _mul(int a, int b) =>
      (a * (b & 0xFFFF) + ((a * (b >> 16) & 0xFFFF) << 16)) & _mask;

  static int _finalize(int value) {
    var h = value;
    h ^= h >> 16;
    h = _mul(h, 0x85EBCA6B);
    h ^= h >> 13;
    h = _mul(h, 0xC2B2AE35);
    return h ^ (h >> 16);
  }

  /// The next value, 0 to 2^32 - 1.
  int next() {
    _state = (_state + 0x9E3779B9) & _mask;
    return _finalize(_state);
  }

  /// A value from 0 to [n] - 1; [n] must be positive.
  int below(int n) => next() % n;

  /// One of [choices], which must not be empty.
  T pick<T>(List<T> choices) => choices[below(choices.length)];

  /// One of `steps + 1` evenly spaced values from [min] to [max].
  double step(double min, double max, int steps) =>
      steps <= 0 ? min : min + (max - min) * below(steps + 1) / steps;
}
