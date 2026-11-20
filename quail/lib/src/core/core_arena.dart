import 'package:quail/src/core/c_struct.dart';
import 'package:quail/src/core/core.dart';
import 'package:quail/src/core/core_calls.dart';
import 'package:quail/src/core/core_memory.dart';
import 'package:quail/src/core/struct_ref.dart';

/// Allocations in the core's memory that are freed together.
final class CoreArena {
  /// An empty arena on [calls].
  factory(CoreCalls calls) = CoreArena._;

  new _(this.calls);

  /// The core the memory belongs to.
  final CoreCalls calls;

  final List<int> _blocks = [];

  /// The core's memory.
  CoreMemory get memory => calls.memory;

  /// Allocates [size] zeroed bytes.
  int alloc(int size) {
    final address = memory.alloc(size);
    _blocks.add(address);
    return address;
  }

  /// Allocates a zeroed struct of [type] with its `struct_size` set.
  StructRef struct(CStruct type) {
    final size = type.size(memory.pointerSize);
    final ref = StructRef(memory, alloc(size), type);
    if (type.has('struct_size')) {
      ref.setI32('struct_size', size);
    }
    return ref;
  }

  /// Copies [bytes] into the arena (with one spare byte) and returns
  /// their address.
  int bytes(List<int> bytes) {
    final address = alloc(bytes.length + 1);
    memory.write(address, bytes);
    return address;
  }

  /// A pointer-sized out parameter.
  int slot() => alloc(memory.pointerSize);

  /// Frees everything allocated here.
  void release() {
    _blocks
      ..forEach(memory.free)
      ..clear();
  }
}

/// Runs [body] with an arena on the platform's core, after checking its
/// ABI, and frees the arena afterwards.
T withCore<T>(T Function(CoreArena arena) body) {
  final arena = CoreArena(checkedCore());
  try {
    return body(arena);
  } finally {
    arena.release();
  }
}
