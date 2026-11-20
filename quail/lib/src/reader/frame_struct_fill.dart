import 'dart:ffi';

import 'package:quail/src/native/frame_struct.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';

/// Fills [f] with [frame]'s layout over [pixels].
void fillFrame(Pointer<FrameStruct> f, NativeFrame pixels, FrameView frame) {
  f.ref
    ..structSize = sizeOf<FrameStruct>()
    ..pixels = pixels.pointer
    ..length = pixels.length
    ..width = frame.width
    ..height = frame.height
    ..rowStride = frame.rowStride
    ..format = frame.format.index
    ..rotation = frame.rotation
    ..cropLeft = frame.crop?.left ?? 0
    ..cropTop = frame.crop?.top ?? 0
    ..cropWidth = frame.crop?.width ?? 0
    ..cropHeight = frame.crop?.height ?? 0;
}
