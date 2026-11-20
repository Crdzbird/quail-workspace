import 'package:quail/src/core/core.dart';
import 'package:quail/src/reader/frame_view.dart';

/// A frame's pixels copied once into the core's memory (ADR 0008). The
/// owner frees it; on native targets its [address] can cross isolates.
final class NativeFrame {
  /// Wraps memory at [address] holding [length] bytes.
  factory(int address, int length) = NativeFrame._;

  new _(this.address, this.length);

  /// Copies the pixels of [frame] into new memory of the core.
  factory copy(FrameView frame) {
    final length = frame.pixels.length;
    final address = core.memory.alloc(length);
    core.memory.write(address, frame.pixels);
    return NativeFrame._(address, length);
  }

  /// Address of the first byte.
  final int address;

  /// Number of bytes.
  final int length;

  /// Frees the memory. Call exactly once.
  void free() => core.memory.free(address);
}
