import 'dart:typed_data';

import 'package:quail/src/core/core_memory.dart';

/// A wasm32 memory image built in Dart for a call in another module
/// instance (the reader's Web Worker, ADR 0023). Addresses are offsets
/// from the start of the image; every non-null pointer written is listed
/// in [relocations] so the receiver can add its own base address.
final class ImageMemory implements CoreMemory {
  /// An empty image.
  factory() = ImageMemory._;

  new _();

  var _bytes = Uint8List(4096);
  var _top = 8;

  /// Offsets of pointer fields to relocate.
  final List<int> relocations = [];

  ByteData get _view => ByteData.sublistView(_bytes);

  /// The bytes written so far.
  Uint8List get image => Uint8List.sublistView(_bytes, 0, _top);

  @override
  int get pointerSize => 4;

  @override
  int alloc(int size) {
    final at = (_top + 7) & ~7;
    _top = at + (size < 1 ? 1 : size);
    if (_top > _bytes.length) {
      _bytes = Uint8List(_top * 2)..setAll(0, _bytes);
    }
    return at;
  }

  @override
  void free(int address) {}

  @override
  void setU8(int address, int value) => _bytes[address] = value;

  @override
  void setI32(int address, int value) =>
      _view.setInt32(address, value.toSigned(32), Endian.little);

  @override
  void setI64(int address, int value) {
    _view
      ..setUint32(address, value & 0xFFFFFFFF, Endian.little)
      ..setUint32(address + 4, 0, Endian.little);
  }

  @override
  void setPointer(int address, int value) {
    _view.setUint32(address, value, Endian.little);
    if (value != 0) {
      relocations.add(address);
    }
  }

  @override
  int getU8(int address) => _bytes[address];

  @override
  int getI32(int address) => _view.getInt32(address, Endian.little);

  @override
  int getU32(int address) => _view.getUint32(address, Endian.little);

  @override
  double getF64(int address) => _view.getFloat64(address, Endian.little);

  @override
  int getPointer(int address) => getU32(address);

  @override
  void write(int address, List<int> bytes) =>
      _bytes.setRange(address, address + bytes.length, bytes);

  @override
  Uint8List read(int address, int length) =>
      Uint8List.fromList(_bytes.sublist(address, address + length));
}
