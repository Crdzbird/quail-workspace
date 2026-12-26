int _mul(int a, int b) =>
    ((a & 0xFFFF) * b + (((a >> 16) * b) & 0xFFFF) * 0x10000) & 0xFFFFFFFF;

int _mix(int h) {
  var x = h & 0xFFFFFFFF;
  x = _mul(x ^ (x >> 16), 0x85EBCA6B);
  x = _mul(x ^ (x >> 13), 0xC2B2AE35);
  return x ^ (x >> 16);
}

/// A 32-bit xorshift generator (G. Marsaglia, 2003) seeded through
/// MurmurHash3's finalizer, in arithmetic that gives the same numbers on
/// the VM, in JavaScript and in WebAssembly, so a sender and a receiver on
/// different platforms pick the same blocks (ADR 0076).
final class StreamRandom {
  /// Starts from [seed].
  factory(int seed) = StreamRandom._;

  new _(int seed) : _s = _mix(seed) == 0 ? 0x9E3779B9 : _mix(seed);

  int _s;

  /// The next number, 0 to 2^32 - 1.
  int next() {
    var x = _s;
    x ^= (x << 13) & 0xFFFFFFFF;
    x ^= x >> 17;
    x ^= (x << 5) & 0xFFFFFFFF;
    return _s = x & 0xFFFFFFFF;
  }

  /// A number from 0 to 1, 1 excluded.
  double unit() => next() / 4294967296;

  /// A number from 0 to [n] - 1.
  int below(int n) => next() % n;
}
