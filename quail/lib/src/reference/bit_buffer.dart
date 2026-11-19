/// An append-only sequence of bits, most significant bit first.
final class BitBuffer {
  /// Creates an empty buffer.
  factory() = BitBuffer._;

  new _();

  /// The bits appended so far.
  final List<bool> bits = <bool>[];

  /// Number of bits.
  int get length => bits.length;

  /// Appends the low [count] bits of [value], most significant first.
  void append(int value, int count) {
    for (var i = count - 1; i >= 0; i--) {
      bits.add((value >> i) & 1 != 0);
    }
  }

  /// Appends all of [other].
  void appendAll(List<bool> other) => bits.addAll(other);
}
