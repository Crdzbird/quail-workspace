import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:quail/src/core/core_memory.dart';

/// Process memory through `dart:ffi`. Allocations use the C allocator, so
/// an address may be freed on another isolate (ADR 0008).
final class FfiMemory implements CoreMemory {
  /// The process memory.
  const factory() = FfiMemory._;

  const new _();

  @override
  int get pointerSize => sizeOf<IntPtr>();

  @override
  int alloc(int size) => calloc<Uint8>(size < 1 ? 1 : size).address;

  @override
  void free(int address) => calloc.free(Pointer<Uint8>.fromAddress(address));

  @override
  void setU8(int address, int value) =>
      Pointer<Uint8>.fromAddress(address).value = value;

  @override
  void setI32(int address, int value) =>
      Pointer<Int32>.fromAddress(address).value = value.toSigned(32);

  @override
  void setI64(int address, int value) =>
      Pointer<Int64>.fromAddress(address).value = value;

  @override
  void setPointer(int address, int value) =>
      Pointer<IntPtr>.fromAddress(address).value = value;

  @override
  int getU8(int address) => Pointer<Uint8>.fromAddress(address).value;

  @override
  int getI32(int address) => Pointer<Int32>.fromAddress(address).value;

  @override
  int getU32(int address) => Pointer<Uint32>.fromAddress(address).value;

  @override
  double getF64(int address) => Pointer<Double>.fromAddress(address).value;

  @override
  int getPointer(int address) => Pointer<IntPtr>.fromAddress(address).value;

  @override
  void write(int address, List<int> bytes) =>
      Pointer<Uint8>.fromAddress(address)
          .asTypedList(bytes.length)
          .setAll(0, bytes);

  @override
  Uint8List read(int address, int length) => Uint8List.fromList(
    Pointer<Uint8>.fromAddress(address).asTypedList(length),
  );
}
