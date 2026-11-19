import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:quail/src/api/native_status.dart';
import 'package:quail/src/native/frame_struct.dart';
import 'package:quail/src/native/quality_struct.dart';
import 'package:quail/src/native/read_native.dart';
import 'package:quail/src/reader/frame_struct_fill.dart';
import 'package:quail/src/reader/frame_view.dart';
import 'package:quail/src/reader/native_frame.dart';
import 'package:quail/src/reader/qr_frame_quality.dart';

/// Measures [frame] (or its crop) already copied to [pixels]; see
/// `qr_measure`.
QrFrameQuality measureNative(NativeFrame pixels, FrameView frame) =>
    using((arena) {
      ensureAbi();
      final f = arena<FrameStruct>();
      fillFrame(f, pixels, frame);
      final q = arena<QualityStruct>()
        ..ref.structSize = sizeOf<QualityStruct>();
      checkStatus(qrMeasure(f, q), 'measure');
      return QrFrameQuality(
        sharpness: q.ref.sharpness,
        contrast: q.ref.contrast,
        brightness: q.ref.brightness,
        glare: q.ref.glare,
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
