import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:quail/src/reader/frame_view.dart';

/// A frame's pixels copied once into native memory (ADR 0008). The owner
/// frees it; its [address] can cross isolates.
final class NativeFrame {
  /// Wraps memory at [address] holding [length] bytes.
  factory(int address, int length) = NativeFrame._;

  new _(this.address, this.length);

  /// Copies the pixels of [frame] into new native memory.
  factory copy(FrameView frame) {
    final length = frame.pixels.length;
    final memory = malloc<Uint8>(length < 1 ? 1 : length);
    memory.asTypedList(length).setAll(0, frame.pixels);
    return NativeFrame._(memory.address, length);
  }

  /// Address of the first byte.
  final int address;

  /// Number of bytes.
  final int length;

  /// The memory as a pointer.
  Pointer<Uint8> get pointer => Pointer<Uint8>.fromAddress(address);

  /// Frees the memory. Call exactly once.
  void free() => malloc.free(pointer);
}
