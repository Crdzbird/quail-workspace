import 'dart:typed_data';

import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/core_buffer.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_read_options.dart';
import 'package:quail/src/reader/read_call.dart';

/// Runs one reader pass over [pixels] laid out as [frame] and returns the
/// raw result buffer. Throws a `QuailException` for rejected input.
Uint8List readPass(NativeFrame pixels, FrameView frame, QrReadOptions o) =>
    withCore((arena) {
      final call = writeReadCall(arena, pixels, frame, o);
      checkStatus(
        arena.calls.read(call.frame.address, call.options.address, call.out),
        'read',
      );
      return takeBuffer(arena.calls, arena.memory.getPointer(call.out));
    });
