import 'package:quail/src/compress/bit_model.dart';

const int _top = 16777216;
const int _span = 4294967296;

/// A binary range coder (ADR 0068), as in LZMA, written with integer
/// arithmetic only so the VM, JavaScript and WebAssembly agree.
final class RangeEncoder {
  /// Creates an empty encoder.
  factory() = RangeEncoder._;

  new _();

  int _low = 0;
  int _range = _span - 1;
  int _cache = 0;
  int _pending = 1;
  final List<int> _out = [];

  /// Codes [bit] with probability [i] of [probs], and adapts it.
  void bit(List<int> probs, int i, int bit) {
    final bound = (_range ~/ probabilityTotal) * probs[i];
    _low += bit == 0 ? 0 : bound;
    _range = bit == 0 ? bound : _range - bound;
    adapt(probs, i, bit);
    _normalize();
  }

  /// Codes the low [bits] bits of [value] through the bit tree at [base]
  /// of [probs], highest bit first.
  void tree(List<int> probs, int bits, int value, {int base = 0}) {
    var node = 1;
    for (var b = bits - 1; b >= 0; b--) {
      final v = value >> b & 1;
      bit(probs, base + node, v);
      node = node * 2 + v;
    }
  }

  /// Codes the low [bits] bits of [value] at even odds.
  void direct(int value, int bits) {
    for (var b = bits - 1; b >= 0; b--) {
      _range ~/= 2;
      _low += (value >> b & 1) * _range;
      _normalize();
    }
  }

  void _normalize() {
    while (_range < _top) {
      _range *= 256;
      _shiftLow();
    }
  }

  void _shiftLow() {
    if (_low % _span < 0xFF000000 || _low >= _span) {
      final carry = _low >= _span ? 1 : 0;
      var byte = _cache;
      for (; _pending > 0; _pending--) {
        _out.add((byte + carry) % 256);
        byte = 0xFF;
      }
      _cache = _low % _span ~/ _top;
    }
    _pending++;
    _low = _low % _top * 256;
  }

  /// The coded bytes: the value with the most trailing zero bits in the
  /// final interval, without its always zero first byte and with its
  /// trailing zero bytes dropped, which the decoder reads back as zeros.
  List<int> finish() {
    for (var m = _span; m >= 1; m ~/= 2) {
      final value = (_low + m - 1) ~/ m * m;
      if (value < _low + _range) {
        _low = value;
        break;
      }
    }
    for (var i = 0; i < 5; i++) {
      _shiftLow();
    }
    var end = _out.length;
    while (end > 1 && _out[end - 1] == 0) {
      end--;
    }
    return _out.sublist(1, end);
  }
}
