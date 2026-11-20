import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/structs_read.dart';
import 'package:quail/src/core/web/image_calls.dart';
import 'package:quail/src/core/web/image_memory.dart';
import 'package:quail/src/core/web/worker_messages.dart';
import 'package:quail/src/reader/frame_struct_fill.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_frame_quality.dart';
import 'package:quail/src/reader/qr_read_options.dart';
import 'package:quail/src/reader/read_call.dart';

/// Sends a message built for an id and completes with the reply.
typedef WorkerSend = Future<JSObject> Function(JSObject Function(int id));

int _status(JSObject reply) =>
    reply.getProperty<JSNumber>('status'.toJS).toDartInt;

/// One reader pass over [frame] with [o] in the worker; returns the raw
/// result buffer, as `readPass` does on native targets.
Future<Uint8List> workerRead(
  WorkerSend send,
  FrameView frame,
  QrReadOptions o,
) async {
  final image = ImageMemory();
  final arena = CoreArena(ImageCalls(image));
  final pixels = NativeFrame(arena.bytes(frame.pixels), frame.pixels.length);
  final call = writeReadCall(arena, pixels, frame, o);
  final reply = await send(
    (id) => callMessage(id, 'read', image, [
      call.frame.address,
      call.options.address,
      call.out,
    ], buffer: call.out),
  );
  checkStatus(_status(reply), 'read');
  return replyBytes(reply, 'bytes')!;
}

/// Measures [frame] in the worker, as `measureNative` does.
Future<QrFrameQuality> workerMeasure(WorkerSend send, FrameView frame) async {
  final image = ImageMemory();
  final arena = CoreArena(ImageCalls(image));
  final pixels = NativeFrame(arena.bytes(frame.pixels), frame.pixels.length);
  final f = fillFrame(arena, pixels, frame);
  final q = arena.struct(qualityStruct);
  final size = qualityStruct.size(4);
  final reply = await send(
    (id) => callMessage(
      id,
      'measure',
      image,
      [f.address, q.address],
      region: (q.address, size),
    ),
  );
  checkStatus(_status(reply), 'measure');
  final view = ByteData.sublistView(replyBytes(reply, 'region')!);
  double at(String name) =>
      view.getFloat64(qualityStruct.offset(name, 4), Endian.little);
  return QrFrameQuality(
    sharpness: at('sharpness'),
    contrast: at('contrast'),
    brightness: at('brightness'),
    glare: at('glare'),
  );
}
