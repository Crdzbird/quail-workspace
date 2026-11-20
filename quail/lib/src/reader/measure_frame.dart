import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/core/core_arena.dart';
import 'package:quail/src/core/structs_read.dart';
import 'package:quail/src/reader/frame_struct_fill.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_frame_quality.dart';

/// Measures [frame] (or its crop) already copied to [pixels]; see
/// `qr_measure`.
QrFrameQuality measureNative(NativeFrame pixels, FrameView frame) =>
    withCore((arena) {
      final f = fillFrame(arena, pixels, frame);
      final q = arena.struct(qualityStruct);
      checkStatus(arena.calls.measure(f.address, q.address), 'measure');
      return QrFrameQuality(
        sharpness: q.getF64('sharpness'),
        contrast: q.getF64('contrast'),
        brightness: q.getF64('brightness'),
        glare: q.getF64('glare'),
      );
    });

/// Measures [frame] on the calling isolate.
QrFrameQuality measureFrame(FrameView frame) {
  final pixels = NativeFrame.copy(frame);
  try {
    return measureNative(pixels, frame);
  } finally {
    pixels.free();
  }
}
