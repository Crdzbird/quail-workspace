import 'dart:typed_data';

/// The linear memory the core runs in: process memory on native targets,
/// the WASM heap on the web (ADR 0023). Addresses are plain integers.
abstract interface class CoreMemory {
  /// Size of a pointer in bytes: 8 on 64-bit targets, 4 on wasm32.
  int get pointerSize;

  /// Allocates [size] zeroed bytes (at least one).
  int alloc(int size);

  /// Frees memory returned by [alloc].
  void free(int address);

  /// Writes a `uint8_t`.
  void setU8(int address, int value);

  /// Writes an `int32_t` (or `uint32_t`).
  void setI32(int address, int value);

  /// Writes an `int64_t`.
  void setI64(int address, int value);

  /// Writes a pointer.
  void setPointer(int address, int value);

  /// Reads a `uint8_t`.
  int getU8(int address);

  /// Reads an `int32_t`.
  int getI32(int address);

  /// Reads a `uint32_t`.
  int getU32(int address);

  /// Reads a `double`.
  double getF64(int address);

  /// Reads a pointer.
  int getPointer(int address);

  /// Copies [bytes] to [address].
  void write(int address, List<int> bytes);

  /// Copies [length] bytes from [address] into Dart memory.
  Uint8List read(int address, int length);
}
