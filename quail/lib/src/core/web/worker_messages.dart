import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:quail/src/core/web/image_memory.dart';

/// The message asking the reader worker to run [fn] (`read` or `measure`)
/// on a copy of [image], with [args] as offsets into it. [buffer] is the
/// offset of a `qr_buffer*` out slot to return (or -1), [region] a range of
/// the image to copy back (or null).
JSObject callMessage(
  int id,
  String fn,
  ImageMemory image,
  List<int> args, {
  int buffer = -1,
  (int, int)? region,
}) {
  final message = JSObject()
    ..['id'] = id.toJS
    ..['fn'] = fn.toJS
    ..['image'] = Uint8List.fromList(image.image).toJS
    ..['relocations'] = Int32List.fromList(image.relocations).toJS
    ..['args'] = [for (final a in args) a.toJS].toJS
    ..['buffer'] = buffer.toJS;
  if (region != null) {
    message['region'] = [region.$1.toJS, region.$2.toJS].toJS;
  }
  return message;
}

/// The `[image buffer]` transfer list of a [callMessage].
JSArray<JSObject> transferOf(JSObject message) => [
  message
      .getProperty<JSUint8Array>('image'.toJS)
      .getProperty<JSObject>('buffer'.toJS),
].toJS;

/// The bytes field [name] of a worker reply, or null.
Uint8List? replyBytes(JSObject reply, String name) {
  final value = reply.getProperty<JSAny?>(name.toJS);
  return value == null ? null : (value as JSUint8Array).toDart;
}
