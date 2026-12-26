import 'package:quail/src/compress/bit_model.dart';

const int _top = 16777216;

/// Decodes what a `RangeEncoder` wrote (ADR 0068); bytes past the end
/// read as zero.
final class RangeDecoder {
  /// Starts decoding [bytes].
  factory(List<int> bytes) = RangeDecoder._;

  new _(this._bytes) {
    for (var i = 0; i < 4; i++) {
      _code = _code * 256 + _next();
    }
  }

  final List<int> _bytes;
  int _at = 0;
  int _code = 0;
  int _range = 4294967295;

  int _next() => _at < _bytes.length ? _bytes[_at++] : 0;

  /// A bit coded with probability [i] of [probs], adapting it.
  int bit(List<int> probs, int i) {
    final bound = (_range ~/ probabilityTotal) * probs[i];
    final bit = _code < bound ? 0 : 1;
    _code -= bit * bound;
    _range = bit == 0 ? bound : _range - bound;
    adapt(probs, i, bit);
    _normalize();
    return bit;
  }

  /// A [bits] bit value coded through the bit tree at [base] of [probs].
  int tree(List<int> probs, int bits, {int base = 0}) {
    var node = 1;
    for (var b = 0; b < bits; b++) {
      node = node * 2 + bit(probs, base + node);
    }
    return node - (1 << bits);
  }

  /// A [bits] bit value coded at even odds.
  int direct(int bits) {
    var value = 0;
    for (var b = 0; b < bits; b++) {
      _range ~/= 2;
      final bit = _code >= _range ? 1 : 0;
      _code -= bit * _range;
      value = value * 2 + bit;
      _normalize();
    }
    return value;
  }

  void _normalize() {
    while (_range < _top) {
      _range *= 256;
      _code = _code * 256 + _next();
    }
  }
}
