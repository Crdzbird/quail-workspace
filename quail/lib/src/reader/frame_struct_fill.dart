import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/struct_ref.dart';
import 'package:quail/src/core/structs_read.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';

/// Allocates a C `qr_frame` in [arena] for [pixels] laid out as [frame].
StructRef fillFrame(CoreArena arena, NativeFrame pixels, FrameView frame) =>
    arena.struct(frameStruct)
      ..setPointer('pixels', pixels.address)
      ..setI64('length', pixels.length)
      ..setI32('width', frame.width)
      ..setI32('height', frame.height)
      ..setI32('row_stride', frame.rowStride)
      ..setI32('format', frame.format.index)
      ..setI32('rotation', frame.rotation)
      ..setI32('crop_left', frame.crop?.left ?? 0)
      ..setI32('crop_top', frame.crop?.top ?? 0)
      ..setI32('crop_width', frame.crop?.width ?? 0)
      ..setI32('crop_height', frame.crop?.height ?? 0);
