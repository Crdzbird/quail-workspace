import 'dart:typed_data';

/// Reads little-endian values from a `qr_read` result buffer. Reading past
/// the end throws a [FormatException], never a [RangeError].
final class ByteCursor {
  /// Creates a cursor at the start of [bytes].
  factory(Uint8List bytes) = ByteCursor._;

  new _(this.bytes) : _data = ByteData.sublistView(bytes);

  /// The buffer.
  final Uint8List bytes;

  final ByteData _data;

  int _at = 0;

  /// Whether every byte was read.
  bool get done => _at == bytes.length;

  void _need(int count) {
    if (count < 0 || _at + count > bytes.length) {
      throw const FormatException('Truncated qr_read result.');
    }
  }

  /// The next unsigned 32-bit value.
  int u32() {
    _need(4);
    final value = _data.getUint32(_at, Endian.little);
    _at += 4;
    return value;
  }

  /// The next signed 32-bit value.
  int i32() {
    _need(4);
    final value = _data.getInt32(_at, Endian.little);
    _at += 4;
    return value;
  }

  /// The next length-prefixed byte string, copied.
  Uint8List bytesField() {
    final length = u32();
    _need(length);
    final out = Uint8List.fromList(bytes.sublist(_at, _at + length));
    _at += length;
    return out;
  }
}
