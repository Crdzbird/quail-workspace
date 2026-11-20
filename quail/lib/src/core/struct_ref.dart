import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/core_memory.dart';

/// A C struct of type [type] at [address] in [memory].
final class StructRef {
  /// Refers to the struct at [address].
  const factory(CoreMemory memory, int address, CStruct type) = StructRef._;

  const new _(this.memory, this.address, this.type);

  /// The memory holding the struct.
  final CoreMemory memory;

  /// Where it starts.
  final int address;

  /// Its layout.
  final CStruct type;

  /// Address of element [index] of [field].
  int addressOf(String field, [int index = 0]) {
    final ptr = memory.pointerSize;
    return address +
        type.offset(field, ptr) +
        index * type.field(field).size(ptr);
  }

  /// The nested struct in element [index] of [field].
  StructRef at(String field, [int index = 0]) =>
      StructRef(memory, addressOf(field, index), type.field(field).struct!);

  /// Writes a `uint8_t` field.
  void setU8(String field, int value) => memory.setU8(addressOf(field), value);

  /// Writes an `int32_t` or `uint32_t` field, or element [index] of one.
  void setI32(String field, int value, [int index = 0]) =>
      memory.setI32(addressOf(field, index), value);

  /// Writes an `int64_t` field.
  void setI64(String field, int value) =>
      memory.setI64(addressOf(field), value);

  /// Writes a pointer field.
  void setPointer(String field, int value) =>
      memory.setPointer(addressOf(field), value);

  /// Reads an `int32_t` field, or element [index] of one.
  int getI32(String field, [int index = 0]) =>
      memory.getI32(addressOf(field, index));

  /// Reads a `uint32_t` field.
  int getU32(String field) => memory.getU32(addressOf(field));

  /// Reads a `double` field.
  double getF64(String field) => memory.getF64(addressOf(field));
}
