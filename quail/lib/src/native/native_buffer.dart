import 'dart:ffi';
import 'dart:typed_data';

import 'package:quail/src/native/quail_native.dart';

/// Copies a library buffer into Dart memory and frees it at once.
///
/// Results are never handed out as external memory with a native
/// finalizer: `Isolate.exit` (used by `Isolate.run`) transfers such a list
/// without copying, and the exiting isolate's finalizer then frees the
/// buffer under it. One copy keeps every result safe to move between
/// isolates.
Uint8List copyBuffer(Pointer<Void> buffer) {
  final bytes = Uint8List.fromList(
    qrBufferData(buffer).asTypedList(qrBufferSize(buffer)),
  );
  qrBufferFree(buffer);
  return bytes;
}
