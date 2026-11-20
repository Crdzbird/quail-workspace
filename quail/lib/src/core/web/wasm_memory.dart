import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:quail/src/core/core_memory.dart';
import 'package:quail/src/core/web/js_numbers.dart';
import 'package:quail/src/core/web/quail_module.dart';

/// The WASM heap of [module] (wasm32: 4-byte pointers). The heap views are
/// read from the module on every access, because memory growth replaces
/// them.
final class WasmMemory implements CoreMemory {
  /// The heap of [module].
  const factory(QuailModule module) = WasmMemory._;

  const new _(this.module);

  /// The module that owns the heap.
  final QuailModule module;

  static int _get(JSObject heap, int index) =>
      heap.getProperty<JSNumber>(index.toJS).toDartInt;

  static void _set(JSObject heap, int index, int value) =>
      heap.setProperty(index.toJS, value.toJS);

  @override
  int get pointerSize => 4;

  @override
  int alloc(int size) {
    final n = size < 1 ? 1 : size;
    final address = module.malloc(n);
    if (address == 0) {
      throw StateError('The quail WASM heap is out of memory.');
    }
    module.heapU8.fill(0, address, address + n);
    return address;
  }

  @override
  void free(int address) => module.free(address);

  @override
  void setU8(int address, int value) => _set(module.heapU8, address, value);

  @override
  void setI32(int address, int value) =>
      _set(module.heap32, address >> 2, value.toSigned(32));

  @override
  void setI64(int address, int value) {
    if (value < 0 || value > 0x7FFFFFFF) {
      throw RangeError.range(value, 0, 0x7FFFFFFF, 'int64 field');
    }
    _set(module.heap32, address >> 2, value);
    _set(module.heap32, (address >> 2) + 1, 0);
  }

  @override
  void setPointer(int address, int value) =>
      _set(module.heapU32, address >> 2, value);

  @override
  int getU8(int address) => _get(module.heapU8, address);

  @override
  int getI32(int address) => _get(module.heap32, address >> 2);

  @override
  int getU32(int address) => _get(module.heapU32, address >> 2);

  @override
  double getF64(int address) =>
      module.heapF64.getProperty<JSNumber>((address >> 3).toJS).toDartDouble;

  @override
  int getPointer(int address) => getU32(address);

  @override
  void write(int address, List<int> bytes) => module.heapU8.set(
    (bytes is Uint8List ? bytes : Uint8List.fromList(bytes)).toJS,
    address,
  );

  @override
  Uint8List read(int address, int length) =>
      module.heapU8.slice(address, address + length).toDart;
}
