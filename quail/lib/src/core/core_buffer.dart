import 'dart:typed_data';

import 'package:quail/src/core/core_calls.dart';

/// Copies the bytes of the library-owned `qr_buffer` at [buffer] into Dart
/// memory and frees the buffer.
Uint8List takeBuffer(CoreCalls calls, int buffer) {
  final bytes = calls.memory.read(
    calls.bufferData(buffer),
    calls.bufferSize(buffer),
  );
  calls.bufferFree(buffer);
  return bytes;
}

/// The NUL-terminated ASCII string at [address].
String cString(CoreCalls calls, int address) {
  final codes = <int>[];
  for (var at = address; calls.memory.getU8(at) != 0; at++) {
    codes.add(calls.memory.getU8(at));
  }
  return String.fromCharCodes(codes);
}
